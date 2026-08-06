//
//  CardioFitnessViewModel.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte on 29/07/2026.
//
//  Loads the user's Cardio Fitness (VO2 Max) data from HealthKit: the
//  latest reading plus up to a year of history for the trend chart.

import Foundation
import Combine

@MainActor
final class CardioFitnessViewModel: ObservableObject {
    @Published var latestReading: CardioFitnessReading?
    @Published var history: [CardioFitnessReading] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let healthKitService: HealthKitServiceProtocol
    private let healthProfileRepository: HealthProfileRepository
    private let authService: AuthServiceProtocol

    // Defaults used only if no HealthProfile has been saved yet.
    private var profileAge: Double = 45
    private var profileGender: Double = 1

    init(
        healthKitService: HealthKitServiceProtocol,
        healthProfileRepository: HealthProfileRepository,
        authService: AuthServiceProtocol
    ) {
        self.healthKitService = healthKitService
        self.healthProfileRepository = healthProfileRepository
        self.authService = authService
    }

    var fitnessLevel: CardioFitnessLevel? {
        guard let latestReading else { return nil }
        return CardioFitnessLevel.classify(vo2Max: latestReading.vo2Max, age: profileAge, gender: profileGender)
    }

    // Apple Health's own Cardio Fitness chart plots one averaged point
    // per month rather than every individual sample — daily VO2 Max
    // readings are noisy, so a monthly average reads as a much clearer
    // long-term trend.
    var monthlyAverages: [CardioFitnessReading] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: history) { reading in
            calendar.dateComponents([.year, .month], from: reading.date)
        }
        return grouped.compactMap { components, readings in
            guard let monthStart = calendar.date(from: components) else { return nil }
            let average = readings.map(\.vo2Max).reduce(0, +) / Double(readings.count)
            return CardioFitnessReading(date: monthStart, vo2Max: average)
        }
        .sorted { $0.date < $1.date }
    }

    // The overall average level across the full history window, matching
    // the "Average Level" summary Apple Health shows above its chart.
    var averageLevel: CardioFitnessLevel? {
        guard !history.isEmpty else { return fitnessLevel }
        let average = history.map(\.vo2Max).reduce(0, +) / Double(history.count)
        return CardioFitnessLevel.classify(vo2Max: average, age: profileAge, gender: profileGender)
    }

    // How many trailing months (most recent first) have stayed at the
    // current average level — shown as "High · 7 months" style summary.
    var currentLevelDurationInMonths: Int {
        guard let averageLevel else { return 0 }
        var count = 0
        for reading in monthlyAverages.reversed() {
            guard CardioFitnessLevel.classify(vo2Max: reading.vo2Max, age: profileAge, gender: profileGender) == averageLevel else { break }
            count += 1
        }
        return count
    }

    var historyDateRangeDescription: String? {
        guard let first = monthlyAverages.first?.date, let last = monthlyAverages.last?.date else { return nil }
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM yyyy"
        return "\(formatter.string(from: first)) – \(formatter.string(from: last))"
    }

    func loadCardioFitness() async {
        isLoading = true
        errorMessage = nil

        // Classification bands are age- and sex-specific, so the user's
        // profile must be loaded before we can label any reading correctly.
        if let userId = authService.currentUserId(),
           let profile = healthProfileRepository.fetch(for: userId) {
            profileAge = profile.age
            profileGender = profile.gender
        }

        // Ask for HealthKit access up front — a brand new install won't
        // have been asked yet, and every fetch below degrades to "no
        // data" rather than throwing if the user declines.
        try? await healthKitService.requestPermissions()

        // A year of history matches how far back Apple Watch's Cardio
        // Fitness trend typically goes, and is enough to show a
        // meaningful long-term trend for a returning user.
        async let latestValue = healthKitService.fetchCardioFitness()
        async let historyValues = healthKitService.fetchCardioFitnessHistory(daysBack: 365)

        let latest = (try? await latestValue) ?? 0
        let historyRaw = (try? await historyValues) ?? []

        history = historyRaw.map { CardioFitnessReading(date: $0.date, vo2Max: $0.vo2Max) }
        latestReading = latest > 0 ? CardioFitnessReading(date: .now, vo2Max: latest) : history.last

        if latestReading == nil {
            errorMessage = "No Cardio Fitness data found. Apple Watch needs a few outdoor walks or runs to calculate this."
        }

        isLoading = false
    }
}
