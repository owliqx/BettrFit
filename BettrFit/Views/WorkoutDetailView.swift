
import SwiftUI

struct WorkoutDetailView: View {

    let workout: WorkoutRecord

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {

                VStack(spacing: 12) {
                    Image(systemName: workout.icon)
                        .font(.system(size: 48))
                        .foregroundStyle(.green)

                    Text(workout.title)
                        .font(.largeTitle.bold())

                    Text(workout.startDate.formatted(
                        date: .long,
                        time: .shortened
                    ))
                    .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 30)

                LazyVGrid(
                    columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ],
                    spacing: 12
                ) {
                    MetricCard(
                        title: "Dauer",
                        value: workout.formattedDuration,
                        unit: "Gesamt",
                        icon: "clock.fill",
                        color: .green
                    )

                    MetricCard(
                        title: "Kalorien",
                        value: "\(Int(workout.calories))",
                        unit: "kcal",
                        icon: "flame.fill",
                        color: .orange
                    )

                    if let distance = workout.distance {
                        MetricCard(
                            title: "Distanz",
                            value: String(
                                format: "%.2f",
                                distance / 1000
                            ),
                            unit: "km",
                            icon: "point.topleft.down.to.point.bottomright.curvepath",
                            color: .blue
                        )
                    }
                }
            }
            .padding(20)
        }
        .background(Color(.systemBackground))
        .navigationTitle("Trainingsdetails")
        .navigationBarTitleDisplayMode(.inline)
    }
}
