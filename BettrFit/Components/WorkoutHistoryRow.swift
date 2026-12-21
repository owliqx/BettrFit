
import SwiftUI

struct WorkoutHistoryRow: View {

    let workout: WorkoutRecord

    var body: some View {
        HStack(spacing: 14) {

            Image(systemName: workout.icon)
                .font(.title2)
                .foregroundStyle(.green)
                .frame(width: 50, height: 50)
                .background(.green.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 15))

            VStack(alignment: .leading, spacing: 5) {
                Text(workout.title)
                    .font(.headline)

                Text(workout.startDate.formatted(
                    date: .abbreviated,
                    time: .shortened
                ))
                .font(.caption)
                .foregroundStyle(.secondary)

                HStack(spacing: 12) {
                    Label(
                        workout.formattedDuration,
                        systemImage: "clock"
                    )

                    Label(
                        "\(Int(workout.calories)) kcal",
                        systemImage: "flame"
                    )
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .padding(14)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }
}
