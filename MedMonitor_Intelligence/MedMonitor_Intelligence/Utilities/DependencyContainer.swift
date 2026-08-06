//
//  DependencyContainer.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte  on 20/04/2026.
//

import Foundation
import Combine

// - Keychain Protocol
// the IOS keychain is a secure storage solution provided by Apple for storing sensitive data such as
// passwords and other credentials. It offers a way to securely store and retrieve data, 
// ensuring that it is protected from unauthorized access. 
// It also supports features like biometric authentication (Touch ID or Face ID) to further 
// enhance security when accessing the sensitive health data.
protocol KeychainServiceProtocol {
    func save(key: String, value: String) -> Bool
    func retrieve(key: String) -> String?
    func delete(key: String) -> Bool
}

// - Notification Protocol
// Wraps UNUserNotificationCenter so the user can recieve medication reminders.
protocol NotificationServiceProtocol {
    func requestPermission() async throws -> Bool
    func scheduleReminders(for medication: Medication) async
    func cancelReminders(for medicationId: UUID)
    func scheduleHealthCheckReminder(at time: DateComponents) async
    func cancelHealthCheckReminder()
}


//  - Biometric Protocol
// Using Apples LocalAuthentication framework, we can implement biometric authentication to enhance
//  the security of the app.
protocol BiometricServiceProtocol {
    var isAvailable: Bool { get }
    var biometricType: String { get }
    func authenticate(reason: String) async throws -> Bool
}

//  - Auth Protocol
// The authentication protocol defines the methods for user registration, sign-in, sign-out, and session validation.
protocol AuthServiceProtocol {
    func register(firstName: String, surname: String, email: String, password: String, consentGivenAt: Date) throws
    func signIn(email: String, password: String) throws
    func biometricSignIn(email: String) async throws
    func signOut()
    func isSessionValid() -> Bool
    func recordActivity()
    func currentUserId() -> UUID?
    func lastSignedInEmail() -> String?
    func resetPassword(email: String, newPassword: String) throws
}

// - HealthKit Protocol
// The HealthKit protocol defines the methods for requesting permissions and fetching health data such as steps 
// and heart rate.
protocol HealthKitServiceProtocol {
    func requestPermissions() async throws
    func fetchTodaySteps() async throws -> Double
    func fetchHeartRate() async throws -> Double
    func fetchHeartRateVariability() async throws -> Double
    func fetchOxygenSaturation() async throws -> Double
    func fetchRestingHeartRate() async throws -> Double
    func fetchWalkingHeartRate() async throws -> Double
    func fetchWalkingRunningDistance() async throws -> Double
    func fetchBP() async throws -> (systolic: Double, diastolic: Double)
    func fetchCardioFitness() async throws -> Double
    func fetchCardioFitnessHistory(daysBack: Int) async throws -> [(date: Date, vo2Max: Double)]
    func fetchStepsHistory(daysBack: Int) async throws -> [(date: Date, steps: Double)]
}


//  - Persistence Protocol
// The persistence protocol defines the methods for saving and managing the app's data.
protocol PersistenceServiceProtocol {
    func saveContext()
}
//  - Fake Health Service (used only during automated UI testing)
// This is a stand-in for the real Health data connection. Instead of
// actually talking to Apple Health (which needs a popup a real person
// has to tap), it just instantly answers "no data" for everything. This
// puts the app in the same situation as a real user who hasn't shared
// any Health data yet — so the app's normal "no data? use a safe
// default instead" behaviour still gets properly tested.
private final class StubHealthKitService: HealthKitServiceProtocol {
    func requestPermissions() async throws {}
    func fetchTodaySteps() async throws -> Double { 0 }
    func fetchHeartRate() async throws -> Double { 0 }
    func fetchHeartRateVariability() async throws -> Double { 0 }
    func fetchOxygenSaturation() async throws -> Double { 0 }
    func fetchRestingHeartRate() async throws -> Double { 0 }
    func fetchWalkingHeartRate() async throws -> Double { 0 }
    func fetchWalkingRunningDistance() async throws -> Double { 0 }
    func fetchBP() async throws -> (systolic: Double, diastolic: Double) { (0, 0) }
    func fetchCardioFitness() async throws -> Double { 0 }
    func fetchCardioFitnessHistory(daysBack: Int) async throws -> [(date: Date, vo2Max: Double)] { [] }
    func fetchStepsHistory(daysBack: Int) async throws -> [(date: Date, steps: Double)] { [] }
}

//  - Dependency Container
// The dependency container is responsible for managing the dependencies of the app.
//  It provides a centralised location for creating and accessing the services used throughout the app.
@MainActor // The @MainActor attribute ensures that all interactions with the services are performed on the main thread,
final class DependencyContainer: ObservableObject {

    let keychainService: KeychainServiceProtocol
    let biometricService: BiometricServiceProtocol
    let authService: AuthServiceProtocol
    let healthKitService: HealthKitServiceProtocol
    let persistenceService: PersistenceServiceProtocol
    let notificationService: NotificationServiceProtocol

    init(
        keychainService: KeychainServiceProtocol,
        biometricService: BiometricServiceProtocol,
        authService: AuthServiceProtocol,
        healthKitService: HealthKitServiceProtocol,
        persistenceService: PersistenceServiceProtocol,
        notificationService: NotificationServiceProtocol
    ) {
        self.keychainService = keychainService
        self.biometricService = biometricService
        self.authService = authService
        self.healthKitService = healthKitService
        self.persistenceService = persistenceService
        self.notificationService = notificationService
    }

    // - Shared Instance: is a singleton instance of the DependencyContainer that can be accessed throughout the app.
    // there is only one exists
    static let shared: DependencyContainer = {
        let keychain = KeychainManager()
        let biometric = BiometricAuthService()
        let persistence = PersistenceService()
        // When an automated test runs the app, there's no real person around to
        // tap "Allow" on Apple Health's permission popup — so the app would just
        // sit there waiting forever for an answer that never comes. To avoid that,
        // if the app detects it's being run by a test, it uses a fake Health data
        // source that responds instantly with "no data," instead of the real one.
        // This is the same situation a real user with an empty Health app would
        // be in, so the app's normal "no data? use a safe default" logic still
        // gets tested properly.
        let healthKit: HealthKitServiceProtocol = ProcessInfo.processInfo.arguments.contains("UI-Testing")
            ? StubHealthKitService()
            : HealthKitService()
        let notifications = NotificationService()
        let userRepo = UserRepository(persistenceService: persistence)
        let auth = AuthenticationService(
            keychainService: keychain,
            biometricService: biometric,
            userRepository: userRepo
        )

        return DependencyContainer(
            keychainService: keychain,
            biometricService: biometric,
            authService: auth,
            healthKitService: healthKit,
            persistenceService: persistence,
            notificationService: notifications
        )
    }()

}

//  - ML Services
extension DependencyContainer {
    
    // Add these repository properties
    // as! is used in forced downcasting, it is being used here to cast the generic 
    // PersistenceServiceProtocol to a specific PersistenceService that the RiskRepository requires.
   var riskRepository: RiskRepository {
        RiskRepository(persistenceService: persistenceService as! PersistenceService)
    }
    
    var healthRepository: HealthRepository {
        HealthRepository(
            healthKitService: healthKitService,
            persistenceService: persistenceService as! PersistenceService
        )
    }

    var healthProfileRepository: HealthProfileRepository {
        HealthProfileRepository(persistenceService: persistenceService as! PersistenceService)
    }

    var mlService: MLServiceProtocol {
        do {
            return try CoreMLService()
        } catch {
            fatalError("Failed to initialize CoreMLService: \(error)")
        }
    }

    var riskAnalysisService: RiskAnalysisService {
        RiskAnalysisService(riskRepository: riskRepository)
    }

    func makeHealthProfileViewModel() -> HealthProfileViewModel {
        HealthProfileViewModel(
            healthProfileRepository: healthProfileRepository,
            authService: authService
        )
    }
    
    var stepGoalRepository: StepGoalRepository {
        StepGoalRepository(persistenceService: persistenceService as! PersistenceService)
    }

    var goalAdjustmentRepository: GoalAdjustmentRepository {
        GoalAdjustmentRepository(persistenceService: persistenceService as! PersistenceService)
    }

    func makeStepGoalViewModel() -> StepGoalViewModel {
        StepGoalViewModel(
            stepGoalRepository: stepGoalRepository,
            goalAdjustmentRepository: goalAdjustmentRepository,
            analysisService: StepGoalAnalysisService(),
            healthKitService: healthKitService,
            authService: authService
        )
    }
    
    var symptomRepository: SymptomRepository {
        SymptomRepository(persistenceService: persistenceService as! PersistenceService)
    }
    
    func makeRiskPredictionViewModel() -> RiskPredictionViewModel {
        RiskPredictionViewModel(
            mlService: mlService,
            riskAnalysisService: riskAnalysisService,
            healthRepository: healthRepository,
            riskRepository: riskRepository,
            healthProfileRepository: healthProfileRepository,
            authService: authService,
            symptomRepository: symptomRepository,
            correlationService: SymptomRiskCorrelationService()
        )
    }

    var medicationRepository: MedicationRepository {
        MedicationRepository(persistenceService: persistenceService as! PersistenceService)
    }

    func makeMedicationViewModel() -> MedicationViewModel {
        MedicationViewModel(
            medicationRepository: medicationRepository,
            notificationService: notificationService,
            authService: authService
        )
    }

    func makeCardioFitnessViewModel() -> CardioFitnessViewModel {
        CardioFitnessViewModel(
            healthKitService: healthKitService,
            healthProfileRepository: healthProfileRepository,
            authService: authService
        )
    }

}



