import SwiftUI

struct SettingsView: View {
    @Environment(BlockingService.self) private var blocking

    var body: some View {
        NavigationStack {
            List {
                Section("Compte") {
                    LabeledContent("Plan", value: "Free")
                    NavigationLink("Passer à Lumen Pro") { PaywallView() }
                }
                Section("Permissions") {
                    LabeledContent("Family Controls") {
                        Text(authLabel).foregroundStyle(authColor)
                    }
                    Button("Re-demander l'autorisation") {
                        Task { await blocking.requestAuthorizationIfNeeded() }
                    }
                }
                Section("À propos") {
                    LabeledContent("Version", value: "1.0.0")
                    Link("Politique de confidentialité", destination: URL(string: "https://example.com/privacy")!)
                }
            }
            .navigationTitle("Réglages")
        }
    }

    private var authLabel: String {
        switch blocking.authState {
        case .authorized: "Autorisé"
        case .denied: "Refusé"
        case .unknown: "Non demandé"
        }
    }

    private var authColor: Color {
        switch blocking.authState {
        case .authorized: Theme.Color.success
        case .denied: .red
        case .unknown: Theme.Color.textSecondary
        }
    }
}

struct PaywallView: View {
    var body: some View {
        ZStack {
            Theme.Color.dusk.ignoresSafeArea()
            VStack(spacing: Theme.Spacing.lg) {
                Spacer()
                Image(systemName: "sparkles")
                    .font(.system(size: 64))
                    .foregroundStyle(.white)
                Text("Lumen Pro")
                    .font(Theme.Font.displayL)
                    .foregroundStyle(.white)
                Text("Plages illimitées · Mode strict · Group sessions · Stats illimitées")
                    .font(Theme.Font.bodyM)
                    .foregroundStyle(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, Theme.Spacing.xl)
                Spacer()
                PrimaryButton(title: "Essai gratuit 7 jours") { }
                    .padding(.horizontal, Theme.Spacing.lg)
                Text("Puis 4,99 €/mois · Annulable à tout moment")
                    .font(Theme.Font.caption)
                    .foregroundStyle(.white.opacity(0.6))
                    .padding(.bottom, Theme.Spacing.lg)
            }
        }
    }
}
