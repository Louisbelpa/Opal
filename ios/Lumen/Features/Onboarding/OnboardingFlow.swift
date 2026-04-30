import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

struct OnboardingFlow: View {
    let onFinish: () -> Void
    @State private var step: Int = 0
    @State private var showPermissionHelp = false
    @Environment(BlockingService.self) private var blocking
    @Environment(\.openURL) private var openURL

    private let steps: [Step] = [
        .init(title: "Reprends ton attention.",
              subtitle: "Lumen met sur pause les apps qui te volent du temps.",
              symbol: "moon.stars.fill"),
        .init(title: "Choisis tes plages de focus.",
              subtitle: "Une session, un horaire récurrent, ou les deux. À toi de voir.",
              symbol: "clock.badge.checkmark.fill"),
        .init(title: "Vois la lumière revenir.",
              subtitle: "Streaks, gems, statistiques : suis ta progression sans pression.",
              symbol: "sun.max.fill")
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                Image(systemName: steps[step].symbol)
                    .font(.system(size: 72, weight: .bold))
                    .foregroundStyle(Theme.Color.accentPrimary)
                    .padding(.top, Theme.Spacing.xl)

                Text(steps[step].title)
                    .font(Theme.Font.displayL)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(Color.primary)
                    .padding(.horizontal, Theme.Spacing.lg)

                Text(steps[step].subtitle)
                    .font(Theme.Font.bodyM)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(Color.secondary)
                    .padding(.horizontal, Theme.Spacing.lg)

                HStack(spacing: Theme.Spacing.sm) {
                    ForEach(steps.indices, id: \.self) { i in
                        Capsule()
                            .fill(i == step ? Theme.Color.accentPrimary : Color.secondary.opacity(0.3))
                            .frame(width: i == step ? 24 : 8, height: 8)
                    }
                }

                PrimaryButton(title: step == steps.count - 1 ? "Activer le blocage d'apps" : "Continuer") {
                    Task {
                        if step == steps.count - 1 {
                            await blocking.requestAuthorizationIfNeeded()
                            if blocking.authState == .authorized {
                                UserDefaults.standard.set(true, forKey: "hasOnboarded")
                                onFinish()
                            } else {
                                showPermissionHelp = true
                            }
                        } else {
                            step += 1
                        }
                    }
                }
                .padding(.horizontal, Theme.Spacing.lg)

                if showPermissionHelp {
                    VStack(spacing: Theme.Spacing.sm) {
                        Text("Autorisation requise: sans Family Controls, Lumen ne peut pas bloquer les apps.")
                            .font(Theme.Font.caption)
                            .multilineTextAlignment(.center)
                            .foregroundStyle(Color.secondary)
                        Text("Ouvre les Réglages iOS, autorise Lumen, puis reviens ici.")
                            .font(Theme.Font.caption)
                            .multilineTextAlignment(.center)
                            .foregroundStyle(Color.secondary)
                        Button("Ouvrir Réglages iOS") {
                            guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
                            openURL(url)
                        }
                        .font(Theme.Font.bodyM.weight(.semibold))
                    }
                    .padding(.horizontal, Theme.Spacing.lg)
                }

                Button("Passer pour l'instant") {
                    UserDefaults.standard.set(true, forKey: "hasOnboarded")
                    onFinish()
                }
                .font(Theme.Font.caption)
                .foregroundStyle(Color.secondary)
                .padding(.bottom, Theme.Spacing.lg)
            }
            .frame(maxWidth: .infinity)
        }
        .background(Theme.Color.surfaceBase.ignoresSafeArea())
    }

    private struct Step {
        let title: String
        let subtitle: String
        let symbol: String
    }
}
