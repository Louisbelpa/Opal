import SwiftUI

struct ActiveSessionView: View {
    @Environment(SessionStore.self) private var session
    @Environment(GamificationService.self) private var gamification
    @Environment(\.dismiss) private var dismiss
    @State private var halo: Bool = false

    var body: some View {
        ZStack {
            Theme.Color.dusk.ignoresSafeArea()
            Circle()
                .fill(Theme.Color.accentPrimary.opacity(0.18))
                .frame(width: 480, height: 480)
                .blur(radius: 60)
                .scaleEffect(halo ? 1.05 : 0.95)
                .animation(.easeInOut(duration: 4).repeatForever(autoreverses: true), value: halo)

            VStack(spacing: Theme.Spacing.xl) {
                Spacer()
                TimerRing(
                    progress: session.progress,
                    label: SessionStore.formatted(session.remaining),
                    sublabel: "restantes"
                )
                .colorScheme(.dark)

                Text("Reste avec moi.")
                    .font(Theme.Font.titleM)
                    .foregroundStyle(.white.opacity(0.85))

                Spacer()

                if let active = session.active {
                    if active.isStrict {
                        Text("Mode strict actif — courage 🔒")
                            .font(Theme.Font.caption)
                            .foregroundStyle(.white.opacity(0.6))
                            .padding(.bottom, Theme.Spacing.lg)
                    } else {
                        Button("Terminer la session") {
                            let earned = gamification.reward(forDuration: active.duration - session.remaining, strict: false)
                            _ = earned
                            session.cancel()
                            dismiss()
                        }
                        .font(Theme.Font.bodyM.weight(.semibold))
                        .foregroundStyle(.white.opacity(0.9))
                        .padding(.bottom, Theme.Spacing.lg)
                    }
                }
            }
            .padding()
        }
        .onAppear { halo = true }
        .onChange(of: session.active?.startedAt) { _, new in
            if new == nil { dismiss() }
        }
    }
}
