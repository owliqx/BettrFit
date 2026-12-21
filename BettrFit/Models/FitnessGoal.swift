//
//  FitnessGoal.swift
//  BettrFit
//
//  Created by Robin Stahl on 23.12.26.
//


import Foundation
import SwiftUI

enum GoalMetric: String, CaseIterable, Identifiable, Codable {
    case steps
    case activeCalories
    case exerciseMinutes
    case walkingDistance

    var id: String { rawValue }

    var title: String {
        switch self {
        case .steps: return "Schritte"
        case .activeCalories: return "Aktive Kalorien"
        case .exerciseMinutes: return "Trainingsminuten"
        case .walkingDistance: return "Gehdistanz"
        }
    }

    var unit: String {
        switch self {
        case .steps: return "Schritte"
        case .activeCalories: return "kcal"
        case .exerciseMinutes: return "Minuten"
        case .walkingDistance: return "km"
        }
    }

    var icon: String {
        switch self {
        case .steps: return "figure.walk"
        case .activeCalories: return "flame.fill"
        case .exerciseMinutes: return "figure.run"
        case .walkingDistance: return "map.fill"
        }
    }

    var color: Color {
        switch self {
        case .steps: return .pink
        case .activeCalories: return .orange
        case .exerciseMinutes: return .green
        case .walkingDistance: return .cyan
        }
    }
}

struct FitnessGoal: Identifiable, Codable {
    var id: UUID
    var metric: GoalMetric
    var target: Double

    init(
        id: UUID = UUID(),
        metric: GoalMetric,
        target: Double
    ) {
        self.id = id
        self.metric = metric
        self.target = target
    }
}
