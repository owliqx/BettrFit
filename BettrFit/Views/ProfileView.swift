
import SwiftUI

struct ProfileView: View {

    var body: some View {
        NavigationStack {
            List {
                Section("Verbindungen") {
                    Label(
                        "Apple Health",
                        systemImage: "heart.fill"
                    )

                    Label(
                        "Apple Watch",
                        systemImage: "applewatch"
                    )
                }

                Section("App") {
                    Label(
                        "Trainingsziele",
                        systemImage: "target"
                    )

                    Label(
                        "Benachrichtigungen",
                        systemImage: "bell"
                    )

                    Label(
                        "Einstellungen",
                        systemImage: "gearshape"
                    )
                }

                Section("Über") {
                    Label(
                        "Version 1.0.0",
                        systemImage: "info.circle"
                    )
                }
            }
            .navigationTitle("Profil")
        }
    }
}

#Preview {
    ProfileView()
        .preferredColorScheme(.dark)
}
