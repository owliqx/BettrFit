
import Foundation
import HealthKit

enum WorkoutType: String, CaseIterable, Identifiable {
    case strength = "Krafttraining"
    case running = "Laufen"
    case cycling = "Radfahren"
    case walking = "Gehen"
    case hiking = "Wandern"
    case swimming = "Schwimmen"
    case yoga = "Yoga"

    var id: String { rawValue }

    var healthKitType: HKWorkoutActivityType {
        switch self {
        case .strength:
            return .traditionalStrengthTraining
        case .running:
            return .running
        case .cycling:
            return .cycling
        case .walking:
            return .walking
        case .hiking:
            return .hiking
        case .swimming:
            return .swimming
        case .yoga:
            return .yoga
        }
    }

    var icon: String {
        switch self {
        case .strength: return "dumbbell.fill"
        case .running: return "figure.run"
        case .cycling: return "bicycle"
        case .walking: return "figure.walk"
        case .hiking: return "figure.hiking"
        case .swimming: return "figure.pool.swim"
        case .yoga: return "figure.yoga"
        }
    }

    var color: String {
        switch self {
        case .strength: return "orange"
        case .running: return "green"
        case .cycling: return "blue"
        case .walking: return "cyan"
        case .hiking: return "brown"
        case .swimming: return "blue"
        case .yoga: return "purple"
        }
    }
}
