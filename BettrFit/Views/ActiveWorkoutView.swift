
import SwiftUI

struct ActiveWorkoutView: View {

    @ObservedObject var manager: WorkoutManager

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 30) {

            HStack {
                Text("AKTIVES TRAINING")
                    .font(.caption.bold())
                    .tracking(2)
                    .foregroundStyle(.secondary)

                Spacer()

                Circle()
                    .fill(manager.isPaused ? .orange : .green)
                    .frame(width: 9, height: 9)

                Text(manager.isPaused ? "Pausiert" : "Live")
                    .font(.caption.bold())
            }

            Spacer()

            VStack(spacing: 12) {
                Image(
                    systemName: manager.currentWorkout?.icon
                        ?? "figure.run"
                )
                .font(.system(size: 48))
                .foregroundStyle(.green)

                Text(manager.currentWorkout?.rawValue ?? "Training")
                    .font(.title.bold())
            }

            TimelineView(.periodic(from: .now, by: 1)) { _ in
                VStack(spacing: 8) {
                    Text("TRAININGSDAUER")
                        .font(.caption.bold())
                        .foregroundStyle(.secondary)

                    Text(timeString(manager.elapsedTime))
                        .font(.system(size: 56, weight: .bold, design: .rounded))
                        .monospacedDigit()
                }
            }

            HStack(spacing: 14) {
                metric(
                    title: "Herzfrequenz",
                    value: "\(Int(manager.heartRate))",
                    unit: "BPM",
                    icon: "heart.fill",
                    color: .red
                )

                metric(
                    title: "Kalorien",
                    value: "\(Int(manager.activeCalories))",
                    unit: "kcal",
                    icon: "flame.fill",
                    color: .orange
                )
            }

            Spacer()

            if manager.isFinished {
                Button {
                    dismiss()
                } label: {
                    Text("Training abschließen")
                        .font(.headline)
                        .foregroundStyle(.black)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(.green)
                        .clipShape(RoundedRectangle(cornerRadius: 18))
                }
            } else {
                HStack(spacing: 14) {

                    Button {
                        if manager.isPaused {
                            manager.resumeWorkout()
                        } else {
                            manager.pauseWorkout()
                        }
                    } label: {
                        Label(
                            manager.isPaused ? "Fortsetzen" : "Pause",
                            systemImage: manager.isPaused
                                ? "play.fill"
                                : "pause.fill"
                        )
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(.secondarySystemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 18))
                    }

                    Button {
                        manager.endWorkout()
                    } label: {
                        Label(
                            "Beenden",
                            systemImage: "stop.fill"
                        )
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(.red)
                        .clipShape(RoundedRectangle(cornerRadius: 18))
                    }
                }
            }
        }
        .padding(24)
        .background(Color(.systemBackground))
    }

    private func metric(
        title: String,
        value: String,
        unit: String,
        icon: String,
        color: Color
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(color)

            Text(value)
                .font(.system(size: 30, weight: .bold))
                .monospacedDigit()

            Text(unit)
                .font(.caption)
                .foregroundStyle(.secondary)

            Text(title)
                .font(.caption.bold())
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 22))
    }

    private func timeString(_ seconds: TimeInterval) -> String {
        let totalSeconds = Int(seconds)
        let hours = totalSeconds / 3600
        let minutes = (totalSeconds % 3600) / 60
        let seconds = totalSeconds % 60

        if hours > 0 {
            return String(
                format: "%02d:%02d:%02d",
                hours, minutes, seconds
            )
        }

        return String(
            format: "%02d:%02d",
            minutes, seconds
        )
    }
}

#Preview {
    ActiveWorkoutView(manager: WorkoutManager())
        .preferredColorScheme(.dark)
}
