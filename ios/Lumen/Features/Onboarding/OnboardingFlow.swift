import SwiftUI

struct OnboardingFlow: View {
    let onFinish: () -> Void
    @State private var step: Int = 0
    @Environment(BlockingService.self) private var blocking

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
        ZStack {
            Theme.Color.surfaceBase.ignoresSafeArea()
            VStack(spacing: Theme.Spacing.xl) {
                Spacer()
                Image(systemName: steps[step].symbol)
                    .font(.system(size: 88, weight: .bold))
                    .foregroundStyle(Theme.Color.dawn)
                    .accessibilityHidden(true)

                VStack(spacing: Theme.Spacing.md) {
                    Text(steps[step].title)
                        .font(Theme.Font.displayL)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(Theme.Color.textPrimary)
                    Text(steps[step].subtitle)
                        .font(Theme.Font.bodyM)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(Theme.Color.textSecondary)
                        .padding(.horizontal, Theme.Spacing.xl)
                }

                Spacer()

                HStack(spacing: Theme.Spacing.sm) {
                    ForEach(steps.indices, id: \.self) { i in
                        Capsule()
                            .fill(i == step ? Theme.Color.accentPrimary : Theme.Color.textSecondary.opacity(0.25))
                            .frame(width: i == step ? 24 : 8, height: 8)
                            .animation(.spring, value: step)
                    }
                }

                PrimaryButton(title: step == steps.count - 1 ? "Activer Lumen" : "Continuer") {
                    Task {
                        if step == steps.count - 1 {
                            await blocking.requestAuthorizationIfNeeded()
                            UserDefaults.standard.set(true, forKey: "hasOnboarded")
                            onFinish()
                        } else {
                            withAnimation(.spring) { step += 1 }
                        }
                    }
                }
                .padding(.horizontal, Theme.Spacing.lg)

                Button("Passer") { onFinish() }
                    .font(Theme.Font.caption)
                    .foregroundStyle(Theme.Color.textSecondary)
                    .padding(.bottom, Theme.Spacing.lg)
            }
        }
    }

    private struct Step {
        let title: String
        let subtitle: String
        let symbol: String
    }
}
