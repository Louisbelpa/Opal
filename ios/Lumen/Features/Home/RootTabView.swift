import SwiftUI

struct RootTabView: View {
    @State private var selectedTab: Tab = .focus

    private enum Tab: Hashable {
        case focus
        case automations
        case insights
        case settings
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tag(Tab.focus)
                .tabItem { Label("Focus", systemImage: "moon.stars.fill") }
            AutomationsHubView()
                .tag(Tab.automations)
                .tabItem { Label("Automations", systemImage: "slider.horizontal.3") }
            StatsView {
                selectedTab = .focus
            }
                .tag(Tab.insights)
                .tabItem { Label("Progrès", systemImage: "chart.bar.xaxis") }
            SettingsView()
                .tag(Tab.settings)
                .tabItem { Label("Réglages", systemImage: "gearshape.fill") }
        }
    }
}

private struct AutomationsHubView: View {
    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                        Text("Prochaine étape")
                            .font(Theme.Font.caption)
                            .foregroundStyle(Theme.Color.textSecondary)
                        Text("Crée d'abord une liste de blocage, puis ajoute une plage ou une limite.")
                            .font(Theme.Font.bodyM)
                            .foregroundStyle(Theme.Color.textPrimary)
                    }
                    NavigationLink {
                        BlocklistsView()
                    } label: {
                        Label("Créer une liste de blocage", systemImage: "plus.circle.fill")
                    }
                }
                Section("Automatiser ton focus") {
                    NavigationLink {
                        BlocklistsView()
                    } label: {
                        Label("Listes de blocage", systemImage: "square.stack.3d.up")
                    }
                    NavigationLink {
                        SchedulesView()
                    } label: {
                        Label("Plages récurrentes", systemImage: "calendar")
                    }
                    NavigationLink {
                        LimitsView()
                    } label: {
                        Label("Limites quotidiennes", systemImage: "hourglass")
                    }
                }
            }
            .navigationTitle("Automatisations")
        }
    }
}
