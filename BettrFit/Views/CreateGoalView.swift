//
//  CreateGoalView.swift
//  BettrFit
//
//  Created by Robin Stahl on 23.12.26.
//


import SwiftUI

struct CreateGoalView: View {

    @ObservedObject var goalManager: GoalManager

    @Environment(\.dismiss) private var dismiss

    private let existingGoal: FitnessGoal?

    @State private var selectedMetric: GoalMetric
    @State private var target: String

    init(
        goalManager: GoalManager,
        existingGoal: FitnessGoal? = nil
    ) {
        self.goalManager = goalManager
        self.existingGoal = existingGoal

        _selectedMetric = State(
            initialValue: existingGoal?.metric ?? .steps
        )

        _target = State(
            initialValue: existingGoal.map {
                String($0.target)
            } ?? "10000"
        )
    }

    private var availableMetrics: [GoalMetric] {
        GoalMetric.allCases.filter { metric in
            metric == existingGoal?.metric ||
            !goalManager.goals.contains {
                $0.metric == metric
            }
        }
    }

    var body: some View {
        Form {

            Section("Zieltyp") {
                Picker("Kennzahl", selection: $selectedMetric) {
                    ForEach(availableMetrics) { metric in
                        Label(
                            metric.title,
                            systemImage: metric.icon
                        )
                        .tag(metric)
                    }
                }
            }

            Section("Zielwert") {
                HStack {
                    TextField(
                        "Zielwert",
                        text: $target
                    )
                    .keyboardType(.decimalPad)

                    Text(selectedMetric.unit)
                        .foregroundStyle(.secondary)
                }
            }

            Section {
                HStack {
                    Image(systemName: selectedMetric.icon)
                        .foregroundStyle(selectedMetric.color)

                    VStack(alignment: .leading, spacing: 4) {
                        Text(selectedMetric.title)
                            .font(.headline)

                        Text("Dein tägliches Ziel")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    Spacer()

                    Text(target.isEmpty ? "0" : target)
                        .font(.headline)
                }
                .padding(.vertical, 6)
            }
        }
        .navigationTitle(
            existingGoal == nil
                ? "Neues Ziel"
                : "Ziel bearbeiten"
        )
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Speichern") {
                    saveGoal()
                }
                .disabled(
                    parsedTarget == nil ||
                    parsedTarget! <= 0
                )
            }
        }
    }

    private var parsedTarget: Double? {
        Double(
            target.replacingOccurrences(of: ",", with: ".")
        )
    }

    private func saveGoal() {
        guard let value = parsedTarget, value > 0 else {
            return
        }

        if let existingGoal {
            goalManager.updateGoal(
                existingGoal,
                target: value
            )
        } else {
            goalManager.addGoal(
                metric: selectedMetric,
                target: value
            )
        }

        dismiss()
    }
}

#Preview {
    NavigationStack {
        CreateGoalView(goalManager: GoalManager())
    }
    .preferredColorScheme(.dark)
}
