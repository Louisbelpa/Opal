import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

struct SettingsView: View {
    @Environment(BlockingService.self) private var blocking
    @Environment(\.openURL) private var openURL

    var body: some View {
        NavigationStack {
            List {
                Section("Protection") {
                    LabeledContent("Statut du blocage") {
                        Text(authLabel).foregroundStyle(authColor)
                    }
                    Text("Si le statut n'est pas autorisé, les sessions ne pourront pas bloquer les apps.")
                        .font(Theme.Font.caption)
                        .foregroundStyle(Theme.Color.textSecondary)
                    Button("Vérifier mes autorisations") {
                        Task { @MainActor in await blocking.requestAuthorizationIfNeeded() }
                    }
                }
                Section("Compte") {
                    LabeledContent("Plan", value: "Free")
                    NavigationLink("Passer à Lumen Pro") { PaywallView() }
                }
                Section("Permissions") {
                    LabeledContent("Family Controls") {
                        Text(authLabel).foregroundStyle(authColor)
                    }
                    Button("Demander l'autorisation") {
                        Task { @MainActor in await blocking.requestAuthorizationIfNeeded() }
                    }
                    if blocking.authState == .denied {
                        Text("L'autorisation est refusée. Active-la dans Réglages iOS pour utiliser le blocage.")
                            .font(Theme.Font.caption)
                            .foregroundStyle(Theme.Color.textSecondary)
                        Button("Ouvrir Réglages iOS") {
                            guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
                            openURL(url)
                        }
                    }
                }
                Section("À propos") {
                    LabeledContent("Version", value: "1.0.0")
                    Link("Politique de confidentialité", destination: URL(string: "https://example.com/privacy")!)
                }
            }
            .navigationTitle("Réglages")
            .onAppear {
                blocking.refreshAuthorizationStatus()
            }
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
