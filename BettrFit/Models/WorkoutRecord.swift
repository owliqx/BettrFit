
import Foundation
import HealthKit

struct WorkoutRecord: Identifiable {
    let id: UUID
    let activityType: HKWorkoutActivityType
    let startDate: Date
    let endDate: Date
    let duration: TimeInterval
    let calories: Double
    let distance: Double?

    init(workout: HKWorkout) {
        id = workout.uuid
        activityType = workout.workoutActivityType
        startDate = workout.startDate
        endDate = workout.endDate
        duration = workout.duration

        calories = workout.totalEnergyBurned?
            .doubleValue(for: .kilocalorie()) ?? 0

        distance = workout.totalDistance?
            .doubleValue(for: .meter())
    }

    var title: String {
        switch activityType {
        case .traditionalStrengthTraining:
            return "Krafttraining"
        case .running:
            return "Laufen"
        case .cycling:
            return "Radfahren"
        case .walking:
            return "Gehen"
        case .hiking:
            return "Wandern"
        case .swimming:
            return "Schwimmen"
        case .yoga:
            return "Yoga"
        default:
            return "Training"
        }
    }

    var icon: String {
        switch activityType {
        case .traditionalStrengthTraining:
            return "dumbbell.fill"
        case .running:
            return "figure.run"
        case .cycling:
            return "bicycle"
        case .walking:
            return "figure.walk"
        case .hiking:
            return "figure.hiking"
        case .swimming:
            return "figure.pool.swim"
        case .yoga:
            return "figure.yoga"
        default:
            return "figure.mixed.cardio"
        }
    }

    var formattedDuration: String {
        let totalSeconds = Int(duration)
        let hours = totalSeconds / 3600
        let minutes = (totalSeconds % 3600) / 60

        if hours > 0 {
            return "\(hours) Std. \(minutes) Min."
        }

        return "\(minutes) Min."
    }
}
