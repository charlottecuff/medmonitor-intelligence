//
//  SymptomRiskCorrelationService.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte  on 14/07/2026.
//

//  SymptomRiskCorrelationService:
//     - single-purpose service that correlates logged symptoms with a risk score in time.
//

import Foundation

final class SymptomRiskCorrelationService {

    private let correlationWindowHours: Double = 48

    // Returns symptoms logged within the correlation window of a risk score's timestamp
    func nearbySymptoms(for riskScore: RiskScore, in symptoms: [Symptom]) -> [Symptom] {
        let windowSeconds = correlationWindowHours * 3600

        return symptoms
            .filter { abs($0.timestamp.timeIntervalSince(riskScore.timestamp)) <= windowSeconds }
            .sorted { $0.timestamp < $1.timestamp }
    }
}

