//
//  GoalsView.swift
//  BettrFit
//
//  Created by Robin Stahl on 23.12.26.
//


import SwiftUI

struct GoalsView: View {

    @ObservedObject var goalManager: GoalManager

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(goalManager.goals) { goal in
                        NavigationLink {
                            CreateGoalView(
                                goalManager: goalManager,
                                existingGoal: goal
                            )
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: goal.metric.icon)
                                    .foregroundStyle(goal.metric.color)
                                    .frame(width: 38, height: 38)
                                    .background(
                                        goal.metric.color.opacity(0.12)
                                    )
                                    .clipShape(RoundedRectangle(cornerRadius: 12))

                                VStack(alignment: .leading, spacing: 4) {
                                    Text(goal.metric.title)
                                        .font(.headline)

                                    Text(
                                        "\(goal.target.formatted()) \(goal.metric.unit)"
                                    )
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                }

                                Spacer()
                            }
                            .padding(.vertical, 4)
                        }
                    }
                    .onDelete { offsets in
                        for index in offsets {
                            goalManager.deleteGoal(
                                goalManager.goals[index]
                            )
                        }
                    }
                } header: {
                    Text("Deine Ziele")
                } footer: {
                    Text("Du kannst maximal drei aktive Ziele gleichzeitig festlegen.")
                }

                Section {
                    NavigationLink {
                        CreateGoalView(goalManager: goalManager)
                    } label: {
                        Label(
                            "Neues Ziel erstellen",
                            systemImage: "plus.circle.fill"
                        )
                        .foregroundStyle(.green)
                    }
                    .disabled(goalManager.goals.count >= 3)
                }
            }
            .navigationTitle("Trainingsziele")
        }
    }
}

#Preview {
    GoalsView(goalManager: GoalManager())
        .preferredColorScheme(.dark)
}
