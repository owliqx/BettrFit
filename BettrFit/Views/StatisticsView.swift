
import SwiftUI

struct StatisticsView: View {

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {

                    Text("Statistiken")
                        .font(.largeTitle.bold())

                    Text("Deine Entwicklung im Überblick.")
                        .foregroundStyle(.secondary)

                    ContentUnavailableView(
                        "Noch keine Statistiken",
                        systemImage: "chart.xyaxis.line",
                        description: Text(
                            "Sobald Daten verfügbar sind, findest du hier deine Fortschritte."
                        )
                    )
                }
                .padding(20)
            }
            .navigationBarHidden(true)
        }
    }
}

#Preview {
    StatisticsView()
        .preferredColorScheme(.dark)
}
