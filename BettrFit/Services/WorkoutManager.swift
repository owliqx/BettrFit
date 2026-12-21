
import Foundation
import HealthKit
import Combine

@MainActor
final class WorkoutManager: NSObject, ObservableObject {

    private let healthStore = HKHealthStore()

    private var workoutSession: HKWorkoutSession?
    private var workoutBuilder: HKLiveWorkoutBuilder?

    @Published private(set) var isRunning = false
    @Published private(set) var isPaused = false
    @Published private(set) var isFinished = false

    @Published private(set) var heartRate: Double = 0
    @Published private(set) var activeCalories: Double = 0
    @Published private(set) var currentWorkout: WorkoutType?

    private var startDate: Date?
    private var pauseDate: Date?
    private var endDate: Date?
    private var totalPausedTime: TimeInterval = 0

    var elapsedTime: TimeInterval {
        guard let startDate else { return 0 }

        let endDate = pauseDate ?? Date()

        return max(
            0,
            endDate.timeIntervalSince(startDate) - totalPausedTime
        )
    }

    // MARK: - Authorization

    func requestAuthorization() async throws {
        guard HKHealthStore.isHealthDataAvailable() else {
            throw WorkoutError.healthKitUnavailable
        }

        let workoutType = HKObjectType.workoutType()

        let heartRateType = HKQuantityType.quantityType(
            forIdentifier: .heartRate
        )!

        let caloriesType = HKQuantityType.quantityType(
            forIdentifier: .activeEnergyBurned
        )!

        let distanceType = HKQuantityType.quantityType(
            forIdentifier: .distanceWalkingRunning
        )!

        let shareTypes: Set<HKSampleType> = [
            workoutType,
            caloriesType,
            distanceType
        ]

        let readTypes: Set<HKObjectType> = [
            workoutType,
            heartRateType,
            caloriesType,
            distanceType
        ]

        try await healthStore.requestAuthorization(
            toShare: shareTypes,
            read: readTypes
        )
    }


    // MARK: - Start Workout

    func startWorkout(type: WorkoutType) throws {
        startDate = Date()
        endDate = nil

        isRunning = true
        isPaused = false
        isFinished = false
        
        let configuration = HKWorkoutConfiguration()
        configuration.activityType = type.healthKitType

        configuration.locationType = [
            .running,
            .cycling,
            .walking,
            .hiking
        ].contains(type) ? .outdoor : .indoor

        let session = try HKWorkoutSession(
            healthStore: healthStore,
            configuration: configuration
        )

        let builder = session.associatedWorkoutBuilder()

        builder.dataSource = HKLiveWorkoutDataSource(
            healthStore: healthStore,
            workoutConfiguration: configuration
        )

        session.delegate = self
        builder.delegate = self

        workoutSession = session
        workoutBuilder = builder

        currentWorkout = type
        startDate = Date()
        pauseDate = nil
        totalPausedTime = 0

        heartRate = 0
        activeCalories = 0
        isFinished = false

        let start = Date()

        session.startActivity(with: start)

        builder.beginCollection(withStart: start) {
            success, error in

            if let error {
                print("Workout start error: \(error)")
                return
            }

            print("Workout collection started: \(success)")
        }
    }

    // MARK: - Pause

    func pauseWorkout() {
        guard isRunning, !isPaused else { return }

        workoutSession?.pause()
        pauseDate = Date()
        isPaused = true
        isRunning = false
    }

    // MARK: - Resume

    func resumeWorkout() {
        guard isPaused else { return }

        if let pauseDate {
            totalPausedTime += Date().timeIntervalSince(pauseDate)
        }

        self.pauseDate = nil

        workoutSession?.resume()

        isPaused = false
        isRunning = true
    }

    // MARK: - End Workout

    func endWorkout() {
        guard let session = workoutSession,
              let builder = workoutBuilder else {
            return
        }

        if let pauseDate {
            totalPausedTime += Date().timeIntervalSince(pauseDate)
            self.pauseDate = nil
        }
        
        endDate = Date()
        isRunning = false
        isPaused = false

        session.end()

        builder.endCollection(withEnd: Date()) {
            [weak self] success, error in

            if let error {
                print("Workout end error: \(error)")
                return
            }

            builder.finishWorkout { workout, error in

                Task { @MainActor [weak self] in
                    guard let self else { return }

                    if let error {
                        print("Workout save error: \(error)")
                    } else {
                        print("Workout saved: \(String(describing: workout))")
                    }

                    self.isRunning = false
                    self.isPaused = false
                    self.isFinished = true

                    self.workoutSession = nil
                    self.workoutBuilder = nil
                }
            }
        }
    }
}

// MARK: - HealthKit Delegate

extension WorkoutManager:
    @preconcurrency HKWorkoutSessionDelegate,
    @preconcurrency HKLiveWorkoutBuilderDelegate {

    nonisolated func workoutSession(
        _ workoutSession: HKWorkoutSession,
        didChangeTo toState: HKWorkoutSessionState,
        from fromState: HKWorkoutSessionState,
        date: Date
    ) {
        // Session state is managed by the WorkoutManager.
    }

    nonisolated func workoutSession(
        _ workoutSession: HKWorkoutSession,
        didFailWithError error: Error
    ) {
        print("Workout session failed: \(error)")
    }

    nonisolated func workoutBuilder(
        _ workoutBuilder: HKLiveWorkoutBuilder,
        didCollectDataOf collectedTypes: Set<HKSampleType>
    ) {
        let heartRateType = HKQuantityType.quantityType(
            forIdentifier: .heartRate
        )!

        let caloriesType = HKQuantityType.quantityType(
            forIdentifier: .activeEnergyBurned
        )!

        if collectedTypes.contains(heartRateType) {
            let statistics = workoutBuilder.statistics(
                for: heartRateType
            )

            let value = statistics?
                .mostRecentQuantity()?
                .doubleValue(
                    for: HKUnit.count().unitDivided(by: .minute())
                )

            Task { @MainActor [weak self] in
                if let value {
                    self?.heartRate = value
                }
            }
        }

        if collectedTypes.contains(caloriesType) {
            let statistics = workoutBuilder.statistics(
                for: caloriesType
            )

            let value = statistics?
                .sumQuantity()?
                .doubleValue(for: .kilocalorie())

            Task { @MainActor [weak self] in
                if let value {
                    self?.activeCalories = value
                }
            }
        }
    }

    nonisolated func workoutBuilderDidCollectEvent(
        _ workoutBuilder: HKLiveWorkoutBuilder
    ) {
        // Reserved for future workout events.
    }
}

// MARK: - Errors

enum WorkoutError: Error {
    case healthKitUnavailable
}
