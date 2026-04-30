import SwiftUI
import SwiftData

struct StartSessionSheet: View {
    let onStart: (TimeInterval, Bool, UUID) -> Void
    @Query(sort: \Blocklist.name, order: .forward) private var blocklists: [Blocklist]

    @State private var minutes: Int = 30
    @State private var strict: Bool = false
    @State private var selectedBlocklistID: UUID?
    private let presets = [15, 30, 60, 90]
    private var selectedBlocklist: Blocklist? {
        guard let selectedBlocklistID else { return nil }
        return blocklists.first(where: { $0.id == selectedBlocklistID })
    }
    private var canStartSession: Bool {
        !blocklists.isEmpty && selectedBlocklistID != nil
    }
    private var primaryCTATitle: String {
        if blocklists.isEmpty { return "Crée une liste pour continuer" }
        return "Lancer ma session focus"
    }
    private var summaryText: String {
        guard let selectedBlocklist else {
            return "Choisis une liste a bloquer pour afficher le resume."
        }
        let strictText = strict ? "Mode strict active" : "Mode strict desactive"
        return "Resume final: \(minutes) min, liste \"\(selectedBlocklist.name)\", \(strictText)."
    }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                Capsule()
                    .fill(Color.secondary.opacity(0.3))
                    .frame(width: 36, height: 4)
                    .padding(.top, Theme.Spacing.sm)

                Text("Nouvelle session focus")
                    .font(Theme.Font.titleM)
                    .foregroundStyle(Color.primary)

                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                Text("Etape 1 sur 3 - Duree")
                    .font(Theme.Font.caption.weight(.semibold))
                    .foregroundStyle(Color.secondary)
                Text("Choisis une duree simple pour ta session.")
                    .font(Theme.Font.caption)
                    .foregroundStyle(Color.secondary)
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 90))], spacing: Theme.Spacing.sm) {
                    ForEach(presets, id: \.self) { p in
                        Button {
                            minutes = p
                        } label: {
                            Text("\(p) min")
                                .font(Theme.Font.bodyM.weight(.semibold))
                                .padding(.horizontal, Theme.Spacing.md)
                                .padding(.vertical, Theme.Spacing.sm)
                                .background(minutes == p ? Theme.Color.accentPrimary : Theme.Color.surfaceElevated)
                                .foregroundStyle(minutes == p ? .white : Color.primary)
                                .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                }
                }
                .padding(Theme.Spacing.md)
                .background(Theme.Color.surfaceElevated)
                .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.md))
                .frame(maxWidth: .infinity, alignment: .leading)

                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                Text("Etape 2 sur 3 - Liste a bloquer")
                    .font(Theme.Font.caption.weight(.semibold))
                    .foregroundStyle(Color.secondary)
                if blocklists.isEmpty {
                    Text("Aucune liste disponible.")
                        .font(Theme.Font.bodyM.weight(.semibold))
                        .foregroundStyle(Color.primary)
                    Text("Pour lancer une session, cree d'abord une liste dans l'onglet Automations.")
                        .font(Theme.Font.caption)
                        .foregroundStyle(.red)
                        .multilineTextAlignment(.leading)
                } else {
                    Picker("Liste", selection: $selectedBlocklistID) {
                        ForEach(blocklists) { b in
                            Text(b.name).tag(Optional(b.id))
                        }
                    }
                    .pickerStyle(.menu)

                    if let selectedBlocklist {
                        Text("Liste selectionnee: \"\(selectedBlocklist.name)\".")
                            .font(Theme.Font.caption)
                            .foregroundStyle(Color.secondary)
                    } else {
                        Text("Selectionne une liste pour continuer.")
                            .font(Theme.Font.caption)
                            .foregroundStyle(.red)
                    }
                }
                }
                .padding(Theme.Spacing.md)
                .background(Theme.Color.surfaceElevated)
                .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.md))
                .frame(maxWidth: .infinity, alignment: .leading)

                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                Text("Etape 3 sur 3 - Niveau de protection")
                    .font(Theme.Font.caption.weight(.semibold))
                    .foregroundStyle(Color.secondary)
                Toggle(isOn: $strict) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Mode strict")
                            .font(Theme.Font.bodyM.weight(.semibold))
                            .foregroundStyle(Color.primary)
                        Text("Si tu veux quitter, il faudra suivre un parcours de sortie avec delai de securite.")
                            .font(Theme.Font.caption)
                            .foregroundStyle(Color.secondary)
                    }
                }
                .tint(Theme.Color.accentPrimary)
                }
                .padding(Theme.Spacing.md)
                .background(Theme.Color.surfaceElevated)
                .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.md))
                .frame(maxWidth: .infinity, alignment: .leading)

                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text("Resume final")
                    .font(Theme.Font.caption.weight(.semibold))
                    .foregroundStyle(Color.secondary)
                Text(summaryText)
                    .font(Theme.Font.caption)
                    .foregroundStyle(Color.primary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                PrimaryButton(title: primaryCTATitle, icon: "play.fill") {
                    guard let blocklistID = selectedBlocklistID else { return }
                    onStart(TimeInterval(minutes * 60), strict, blocklistID)
                }
                .disabled(!canStartSession)
                .opacity(canStartSession ? 1 : 0.6)
                Spacer(minLength: Theme.Spacing.lg)
            }
            .padding(Theme.Spacing.lg)
        }
        .background(Theme.Color.surfaceBase)
        .onAppear {
            if selectedBlocklistID == nil {
                selectedBlocklistID = blocklists.first?.id
            }
        }
    }
}
