
import Foundation
import HealthKit
import Combine

@MainActor
final class WorkoutHistoryManager: ObservableObject {

    private let healthStore = HKHealthStore()

    @Published private(set) var workouts: [WorkoutRecord] = []
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?

    func fetchWorkouts() {
        guard HKHealthStore.isHealthDataAvailable() else {
            errorMessage = "HealthKit ist nicht verfügbar."
            return
        }

        isLoading = true
        errorMessage = nil

        let workoutType = HKObjectType.workoutType()

        let sortDescriptor = NSSortDescriptor(
            key: HKSampleSortIdentifierStartDate,
            ascending: false
        )

        let query = HKSampleQuery(
            sampleType: workoutType,
            predicate: nil,
            limit: 50,
            sortDescriptors: [sortDescriptor]
        ) { [weak self] _, samples, error in

            let records = (samples as? [HKWorkout] ?? [])
                .map { WorkoutRecord(workout: $0) }

            Task { @MainActor [weak self] in
                guard let self else { return }

                if let error {
                    self.errorMessage = error.localizedDescription
                } else {
                    self.workouts = records
                }

                self.isLoading = false
            }
        }

        healthStore.execute(query)
    }
}
