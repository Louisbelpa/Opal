import SwiftUI
import SwiftData
import FamilyControls

struct BlocklistsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Blocklist.name, order: .forward) private var blocklists: [Blocklist]
    @State private var editing: Blocklist?
    @State private var isPresentingEditor = false

    var body: some View {
        NavigationStack {
            Group {
                if blocklists.isEmpty {
                    VStack(spacing: Theme.Spacing.md) {
                        Image(systemName: "square.stack.3d.up.slash")
                            .font(.system(size: 44))
                            .foregroundStyle(Theme.Color.dawn)
                        Text("Aucune liste de blocage")
                            .font(Theme.Font.titleM)
                            .foregroundStyle(Theme.Color.textPrimary)
                        Text("Crée une première liste pour choisir les apps, sites et catégories à bloquer.")
                            .font(Theme.Font.bodyM)
                            .foregroundStyle(Theme.Color.textSecondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, Theme.Spacing.xl)
                        PrimaryButton(title: "Créer une liste", icon: "plus") {
                            editing = nil
                            isPresentingEditor = true
                        }
                        .padding(.horizontal, Theme.Spacing.lg)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Theme.Color.surfaceBase.ignoresSafeArea())
                } else {
                    List {
                        Section("Tes listes") {
                            ForEach(blocklists) { blocklist in
                                Button {
                                    editing = blocklist
                                    isPresentingEditor = true
                                } label: {
                                    HStack {
                                        Image(systemName: blocklist.icon)
                                        Text(blocklist.name)
                                        Spacer()
                                        if !blocklist.familyTokensData.isEmpty {
                                            Text("Configurée")
                                                .font(Theme.Font.caption)
                                                .foregroundStyle(Theme.Color.success)
                                        }
                                    }
                                }
                            }
                            .onDelete(perform: delete)
                        }
                    }
                }
            }
            .navigationTitle("Listes de blocage")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        editing = nil
                        isPresentingEditor = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $isPresentingEditor) {
                BlocklistEditorView(blocklist: editing)
            }
        }
    }

    private func delete(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(blocklists[index])
        }
        try? modelContext.save()
    }
}

private struct BlocklistEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    let blocklist: Blocklist?

    @State private var name: String = ""
    @State private var icon: String = "rectangle.stack"
    @State private var selection = FamilyActivitySelection()
    @State private var showPicker = false
    private let iconOptions = [
        ("Travail", "briefcase.fill"),
        ("Études", "book.fill"),
        ("Détente", "gamecontroller.fill"),
        ("Social", "bubble.left.and.bubble.right.fill")
    ]

    var body: some View {
        NavigationStack {
            Form {
                TextField("Nom", text: $name)
                Picker("Icône", selection: $icon) {
                    ForEach(iconOptions, id: \.1) { option in
                        Label(option.0, systemImage: option.1)
                            .tag(option.1)
                    }
                }
                Button("Choisir apps/sites/catégories") {
                    showPicker = true
                }
                Text(selectionSummary)
                    .font(Theme.Font.caption)
                    .foregroundStyle(Theme.Color.textSecondary)
            }
            .navigationTitle(blocklist == nil ? "Nouvelle liste" : "Modifier la liste")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Annuler") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Enregistrer") {
                        save()
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .onAppear {
                if let blocklist {
                    name = blocklist.name
                    icon = blocklist.icon
                    if let decoded = try? JSONDecoder().decode(FamilyActivitySelection.self, from: blocklist.familyTokensData) {
                        selection = decoded
                    }
                }
            }
            .familyActivityPicker(isPresented: $showPicker, selection: $selection)
        }
    }

    private var selectionSummary: String {
        let apps = selection.applicationTokens.count
        let categories = selection.categoryTokens.count
        let domains = selection.webDomainTokens.count
        return "\(apps) apps • \(categories) catégories • \(domains) sites"
    }

    private func save() {
        let encoded = (try? JSONEncoder().encode(selection)) ?? Data()
        if let blocklist {
            blocklist.name = name
            blocklist.icon = icon
            blocklist.familyTokensData = encoded
        } else {
            modelContext.insert(Blocklist(name: name, icon: icon, familyTokensData: encoded))
        }
        try? modelContext.save()
    }
}
