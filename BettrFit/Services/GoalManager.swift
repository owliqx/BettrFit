//
//  Untitled.swift
//  BettrFit
//
//  Created by Robin Stahl on 23.12.26.
//


import Foundation
import Combine

@MainActor
final class GoalManager: ObservableObject {

    @Published private(set) var goals: [FitnessGoal] = []

    private let storageKey = "bettrfit.fitnessGoals"

    init() {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let savedGoals = try? JSONDecoder().decode(
               [FitnessGoal].self,
               from: data
           ) {
            goals = savedGoals
        } else {
            goals = [
                FitnessGoal(metric: .steps, target: 10000),
                FitnessGoal(metric: .activeCalories, target: 500),
                FitnessGoal(metric: .exerciseMinutes, target: 45)
            ]

            saveGoals()
        }
    }

    func addGoal(
        metric: GoalMetric,
        target: Double
    ) {
        guard goals.count < 3,
              target > 0,
              !goals.contains(where: {
                  $0.metric == metric
              }) else {
            return
        }

        let goal = FitnessGoal(
            metric: metric,
            target: target
        )

        goals.append(goal)
        saveGoals()
    }

    func updateGoal(
        _ goal: FitnessGoal,
        target: Double
    ) {
        guard target > 0,
              let index = goals.firstIndex(where: {
                  $0.id == goal.id
              }) else {
            return
        }

        goals[index].target = target
        saveGoals()
    }

    func deleteGoal(_ goal: FitnessGoal) {
        goals.removeAll { $0.id == goal.id }
        saveGoals()
    }

    private func saveGoals() {
        guard let data = try? JSONEncoder().encode(goals) else {
            return
        }

        UserDefaults.standard.set(data, forKey: storageKey)
    }

    private func loadGoals() {
        guard
            let data = UserDefaults.standard.data(forKey: storageKey),
            let savedGoals = try? JSONDecoder().decode(
                [FitnessGoal].self,
                from: data
            )
        else {
            return
        }

        goals = savedGoals
    }
}
