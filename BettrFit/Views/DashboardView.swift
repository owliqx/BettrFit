
import SwiftUI

struct DashboardView: View {

    @StateObject private var health = HealthKitManager()
    @StateObject private var goalManager = GoalManager()

    // MARK: - Goal Values

    private var goalValues: [GoalMetric: Double] {
        var values: [GoalMetric: Double] = [:]

        if let steps = health.steps {
            values[.steps] = steps
        }

        if let calories = health.activeCalories {
            values[.activeCalories] = calories
        }

        if let minutes = health.exerciseMinutes {
            values[.exerciseMinutes] = minutes
        }

        if let distance = health.walkingDistance {
            values[.walkingDistance] = distance
        }

        return values
    }

    var body: some View {

        NavigationStack {

            ScrollView {

                VStack(alignment: .leading, spacing: 26) {

                    // MARK: - Header

                    HStack {

                        VStack(alignment: .leading, spacing: 5) {

                            HStack(spacing: 6) {
                                Circle()
                                    .fill(
                                        health.isHealthKitAvailable
                                            ? .green
                                            : .red
                                    )
                                    .frame(width: 7, height: 7)

                                Text("Apple Health")
                                    .font(.caption.weight(.medium))
                                    .foregroundStyle(.secondary)
                            }

                            Text("Dein Überblick")
                                .font(.largeTitle.bold())
                        }

                        Spacer()

                        Image(systemName: "person.crop.circle")
                            .font(.system(size: 34))
                            .foregroundStyle(.primary)
                    }

                    // MARK: - Activity & Goals

                    VStack(spacing: 20) {

                        HStack {

                            Text("Deine Ziele")
                                .font(.title2.bold())

                            Spacer()

                            NavigationLink {
                                GoalsView(
                                    goalManager: goalManager
                                )
                            } label: {

                                HStack(spacing: 4) {
                                    Text("Bearbeiten")

                                    Image(
                                        systemName: "chevron.right"
                                    )
                                }
                                .font(.caption.weight(.medium))
                                .foregroundStyle(.green)
                            }
                        }

                        // Dynamic Activity Rings

                        ActivityRingsView(
                            goals: goalManager.goals,
                            values: goalValues
                        )

                        // Individual Goal Progress

                        if goalManager.goals.isEmpty {

                            ContentUnavailableView(
                                "Keine Ziele festgelegt",
                                systemImage: "target",
                                description: Text(
                                    "Erstelle deine ersten Trainingsziele."
                                )
                            )

                        } else {

                            VStack(spacing: 14) {

                                ForEach(goalManager.goals) { goal in

                                    let current =
                                        goalValues[goal.metric] ?? 0

                                    let progress = min(
                                        current / goal.target,
                                        1
                                    )

                                    VStack(spacing: 8) {

                                        HStack {

                                            Circle()
                                                .fill(goal.metric.color)
                                                .frame(
                                                    width: 8,
                                                    height: 8
                                                )

                                            Text(goal.metric.title)
                                                .font(.subheadline)

                                            Spacer()

                                            Text(
                                                "\(current.formatted(.number.precision(.fractionLength(0...1)))) / \(goal.target.formatted()) \(goal.metric.unit)"
                                            )
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                        }

                                        GeometryReader { geometry in

                                            ZStack(alignment: .leading) {

                                                Capsule()
                                                    .fill(
                                                        goal.metric.color.opacity(0.15)
                                                    )

                                                Capsule()
                                                    .fill(goal.metric.color)
                                                    .frame(
                                                        width: geometry.size.width * progress
                                                    )
                                            }
                                        }
                                        .frame(height: 6)
                                    }
                                }
                            }
                        }
                    }
                    .padding(20)
                    .background(
                        Color(.secondarySystemBackground)
                    )
                    .clipShape(
                        RoundedRectangle(cornerRadius: 26)
                    )

                    // MARK: - Health Metrics

                    VStack(alignment: .leading, spacing: 14) {

                        Text("Deine Gesundheit")
                            .font(.title2.bold())

                        LazyVGrid(
                            columns: [
                                GridItem(.flexible()),
                                GridItem(.flexible())
                            ],
                            spacing: 12
                        ) {

                            MetricCard(
                                title: "Schritte",
                                value: health.steps.map {
                                    Int($0).formatted()
                                } ?? "--",
                                unit: "Heute",
                                icon: "figure.walk",
                                color: .green
                            )

                            MetricCard(
                                title: "Aktive Energie",
                                value: health.activeCalories.map {
                                    Int($0).formatted()
                                } ?? "--",
                                unit: "kcal",
                                icon: "flame.fill",
                                color: .pink
                            )

                            MetricCard(
                                title: "Herzfrequenz",
                                value: health.heartRate.map {
                                    Int($0).formatted()
                                } ?? "--",
                                unit: "BPM Ø heute",
                                icon: "heart.fill",
                                color: .red
                            )

                            MetricCard(
                                title: "Gewicht",
                                value: health.bodyMass.map {
                                    Int($0).formatted()
                                } ?? "--",
                                unit: "Gewicht heute",
                                icon: "scalemass",
                                color: .indigo
                            )
                        }
                    }
                }
                .padding(20)
            }
            .background(Color(.systemBackground))
            .toolbar(.hidden, for: .navigationBar)
        }
        .task {
            health.startObserving()
        }
    }
}

#Preview {
    DashboardView()
        .preferredColorScheme(.dark)
}
