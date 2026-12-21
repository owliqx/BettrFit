
import SwiftUI

struct ActivityRingsView: View {

    let goals: [FitnessGoal]
    let values: [GoalMetric: Double]

    private let ringSizes: [CGFloat] = [190, 145, 100]

    var body: some View {
        ZStack {
            ForEach(Array(goals.enumerated()), id: \.element.id) { index, goal in

                let currentValue = values[goal.metric] ?? 0
                let progress = min(
                    currentValue / goal.target,
                    1
                )

                ring(
                    progress: progress,
                    color: goal.metric.color,
                    size: ringSizes[index]
                )
            }

            if goals.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "target")
                        .font(.largeTitle)

                    Text("Keine Ziele")
                        .font(.caption)
                }
                .foregroundStyle(.secondary)
            }
        }
        .frame(width: 210, height: 210)
    }

    private func ring(
        progress: Double,
        color: Color,
        size: CGFloat
    ) -> some View {
        ZStack {
            Circle()
                .stroke(
                    color.opacity(0.15),
                    lineWidth: 13
                )

            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    color,
                    style: StrokeStyle(
                        lineWidth: 13,
                        lineCap: .round
                    )
                )
                .rotationEffect(.degrees(-90))
                .animation(
                    .easeInOut(duration: 0.6),
                    value: progress
                )
        }
        .frame(width: size, height: size)
    }
}
