
import SwiftUI

struct TrainingView: View {

    @StateObject private var workoutManager = WorkoutManager()
    @StateObject private var historyManager = WorkoutHistoryManager()

    @State private var showingWorkout = false
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {

                    // Header
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Dein Training")
                            .font(.largeTitle.bold())

                        Text("Bleib aktiv und erreiche deine Ziele.")
                            .foregroundStyle(.secondary)
                    }

                    // Workout selection
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Training starten")
                            .font(.title2.bold())

                        ForEach(WorkoutType.allCases) { type in
                            Button {
                                startWorkout(type)
                            } label: {
                                HStack(spacing: 14) {
                                    Image(systemName: type.icon)
                                        .font(.title2)
                                        .foregroundStyle(.red)
                                        .frame(width: 44, height: 44)
                                        .background(
                                            .indigo.opacity(0.12)
                                        )
                                        .clipShape(
                                            RoundedRectangle(cornerRadius: 12)
                                        )

                                    Text(type.rawValue)
                                        .font(.headline)
                                        .foregroundStyle(.primary)

                                    Spacer()

                                    Image(systemName: "chevron.right")
                                        .foregroundStyle(.secondary)
                                }
                                .padding(12)
                                .background(
                                    Color(.tertiarySystemBackground)
                                )
                                .clipShape(
                                    RoundedRectangle(cornerRadius: 16)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(18)
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 24))

                    // Workout history
                    VStack(alignment: .leading, spacing: 16) {

                        HStack {
                            Text("Letzte Trainings")
                                .font(.title2.bold())

                            Spacer()

                            Button {
                                historyManager.fetchWorkouts()
                            } label: {
                                Image(systemName: "arrow.clockwise")
                                    .foregroundStyle(.green)
                            }
                        }

                        if historyManager.isLoading {
                            ProgressView()
                                .frame(maxWidth: .infinity)
                                .padding()
                        } else if let error = historyManager.errorMessage {
                            ContentUnavailableView(
                                "Fehler beim Laden",
                                systemImage: "exclamationmark.triangle",
                                description: Text(error)
                            )
                        } else if historyManager.workouts.isEmpty {
                            ContentUnavailableView(
                                "Noch keine Trainings",
                                systemImage: "figure.run",
                                description: Text(
                                    "Deine abgeschlossenen Workouts erscheinen hier."
                                )
                            )
                        } else {
                            LazyVStack(spacing: 12) {
                                ForEach(historyManager.workouts) { workout in
                                    NavigationLink {
                                        WorkoutDetailView(workout: workout)
                                    } label: {
                                        WorkoutHistoryRow(workout: workout)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }
                }
                .padding(20)
            }
            .background(Color(.systemBackground))
            .toolbar(.hidden, for: .navigationBar)
            .task {
                do {
                    try await workoutManager.requestAuthorization()
                    historyManager.fetchWorkouts()
                } catch {
                    errorMessage = error.localizedDescription
                }
            }
            .fullScreenCover(
                isPresented: $showingWorkout,
                onDismiss: {
                    historyManager.fetchWorkouts()
                }
            ) {
                ActiveWorkoutView(manager: workoutManager)
            }
            .alert(
                "Fehler",
                isPresented: Binding(
                    get: { errorMessage != nil },
                    set: { if !$0 { errorMessage = nil } }
                )
            ) {
                Button("OK", role: .cancel) {
                    errorMessage = nil
                }
            } message: {
                Text(errorMessage ?? "")
            }
        }
    }

    private func startWorkout(_ type: WorkoutType) {
        Task {
            do {
                try await workoutManager.requestAuthorization()
                try workoutManager.startWorkout(type: type)
                showingWorkout = true
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }
}

#Preview {
    TrainingView()
        .preferredColorScheme(.dark)
}
