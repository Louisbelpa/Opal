import SwiftUI
import SwiftData

struct ActiveSessionView: View {
    @Environment(SessionStore.self) private var session
    @Environment(SessionOrchestrator.self) private var orchestrator
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var halo: Bool = false
    @State private var now: Date = .now
    @State private var showStrictExitConfirm = false
    private var strictCooldownSeconds: Int? {
        guard let cooldown = orchestrator.strictExitCooldownUntil, cooldown > now else { return nil }
        return Int(cooldown.timeIntervalSince(now).rounded(.up))
    }
    private var strictArmedSeconds: Int? {
        guard let armedUntil = orchestrator.strictExitArmedUntil else { return nil }
        return max(Int(armedUntil.timeIntervalSince(now).rounded(.up)), 0)
    }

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

                Text("Tu es en session focus.")
                    .font(Theme.Font.titleM)
                    .foregroundStyle(.white.opacity(0.85))

                Spacer()

                if let active = session.active {
                    if active.isStrict {
                        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                            Text("Mode strict actif")
                                .font(Theme.Font.bodyM.weight(.semibold))
                                .foregroundStyle(.white.opacity(0.95))
                            Text("Pour quitter, suis les etapes de sortie. Rien n'est coupe sans confirmation finale.")
                                .font(Theme.Font.caption)
                                .foregroundStyle(.white.opacity(0.7))

                            if let cooldown = strictCooldownSeconds {
                                Text("Patiente encore \(cooldown)s avant de relancer une sortie.")
                                    .font(Theme.Font.caption)
                                    .foregroundStyle(.red.opacity(0.85))
                            } else if let armed = strictArmedSeconds {
                                if armed > 0 {
                                    Text("Etape 2 sur 2: delai de securite en cours (\(armed)s).")
                                        .font(Theme.Font.caption)
                                        .foregroundStyle(.white.opacity(0.8))
                                } else {
                                    Text("Etape 2 sur 2: tu peux confirmer l'arret.")
                                        .font(Theme.Font.caption)
                                        .foregroundStyle(.green.opacity(0.9))
                                }
                                Button("Confirmer l'arret de la session") {
                                    _ = orchestrator.confirmStrictExit(context: modelContext)
                                }
                                .font(Theme.Font.bodyM.weight(.semibold))
                                .foregroundStyle(.white.opacity(0.95))
                                .disabled(armed > 0)
                                .opacity(armed > 0 ? 0.5 : 1)
                            } else {
                                Text("Etape 1 sur 2: demarre la procedure de sortie.")
                                    .font(Theme.Font.caption)
                                    .foregroundStyle(.white.opacity(0.8))
                                Button("Demarrer la sortie du mode strict") {
                                    showStrictExitConfirm = true
                                }
                                .font(Theme.Font.bodyM.weight(.semibold))
                                .foregroundStyle(.white.opacity(0.95))
                            }
                        }
                        .padding(Theme.Spacing.md)
                        .background(.white.opacity(0.08))
                        .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.md))
                        Spacer(minLength: Theme.Spacing.lg)
                    } else {
                        VStack(spacing: Theme.Spacing.sm) {
                            Text("Mode standard actif. Tu peux arreter quand tu veux.")
                                .font(Theme.Font.caption)
                                .foregroundStyle(.white.opacity(0.75))
                            Button("Terminer ma session") {
                                orchestrator.stopSessionByUser(context: modelContext)
                            }
                            .font(Theme.Font.bodyM.weight(.semibold))
                            .foregroundStyle(.white.opacity(0.9))
                        }
                        .padding(.bottom, Theme.Spacing.lg)
                    }
                }
            }
            .padding()
        }
        .onAppear { halo = true }
        .onChange(of: session.active?.id) { _, new in
            if new == nil {
                dismiss()
            }
        }
        .task {
            while !Task.isCancelled {
                now = .now
                orchestrator.tick(context: modelContext)
                try? await Task.sleep(for: .seconds(1))
            }
        }
        .alert("Demarrer la sortie du mode strict ?", isPresented: $showStrictExitConfirm) {
            Button("Annuler", role: .cancel) {
                orchestrator.cancelStrictExitFlow(context: modelContext)
            }
            Button("Continuer") {
                orchestrator.beginStrictExitFlow(context: modelContext)
            }
        } message: {
            Text("Tu vas lancer un delai de securite. A la fin, tu devras confirmer une derniere fois pour arreter la session.")
        }
    }
}
