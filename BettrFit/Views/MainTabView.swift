
import SwiftUI

struct MainTabView: View {

    var body: some View {
        TabView {

            DashboardView()
                .tabItem {
                    Label("Dashboard", systemImage: "square.grid.2x2.fill")
                }

            TrainingView()
                .tabItem {
                    Label("Training", systemImage: "figure.run")
                }

            StatisticsView()
                .tabItem {
                    Label("Statistiken", systemImage: "chart.bar.fill")
                }

            ProfileView()
                .tabItem {
                    Label("Profil", systemImage: "person.fill")
                }
        }
        .tint(.indigo)
    }
}

#Preview {
    MainTabView()
        .preferredColorScheme(.dark)
}
