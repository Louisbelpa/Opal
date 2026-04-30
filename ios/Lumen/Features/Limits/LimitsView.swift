import SwiftUI
import SwiftData

struct LimitsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \DailyLimitRule.name, order: .forward) private var rules: [DailyLimitRule]
    @Query(sort: \Blocklist.name, order: .forward) private var blocklists: [Blocklist]
    @Query private var usages: [DailyLimitUsage]

    @State private var selectedBlocklistID: UUID?
    @State private var name = ""
    @State private var minutes = 120

    var body: some View {
        NavigationStack {
            Group {
                if blocklists.isEmpty {
                    VStack(spacing: Theme.Spacing.md) {
                        Image(systemName: "hourglass.badge.exclamationmark")
                            .font(.system(size: 44))
                            .foregroundStyle(Theme.Color.dawn)
                        Text("Impossible d'ajouter une limite")
                            .font(Theme.Font.titleM)
                            .foregroundStyle(Theme.Color.textPrimary)
                        Text("Crée d'abord une liste de blocage pour pouvoir définir une limite quotidienne.")
                            .font(Theme.Font.bodyM)
                            .foregroundStyle(Theme.Color.textSecondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, Theme.Spacing.xl)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Theme.Color.surfaceBase.ignoresSafeArea())
                } else {
                    List {
                        Section("Ajouter une limite") {
                            TextField("Nom", text: $name)
                            Stepper("Budget: \(minutes) min/jour", value: $minutes, in: 15...720, step: 15)
                            Picker("Liste de blocage", selection: $selectedBlocklistID) {
                                ForEach(blocklists) { blocklist in
                                    Text(blocklist.name).tag(Optional(blocklist.id))
                                }
                            }
                            Button("Créer la limite") { createRule() }
                                .disabled(selectedBlocklistID == nil || name.isEmpty)
                        }

                        Section("Limites actives") {
                            if rules.isEmpty {
                                Text("Aucune limite pour l'instant. Crée ta première limite quotidienne.")
                                    .font(Theme.Font.caption)
                                    .foregroundStyle(Theme.Color.textSecondary)
                            }
                            ForEach(rules) { rule in
                                VStack(alignment: .leading, spacing: 4) {
                                    HStack {
                                        Text(rule.name)
                                        Spacer()
                                        Toggle("", isOn: Binding(
                                            get: { rule.isEnabled },
                                            set: { rule.isEnabled = $0; try? modelContext.save() }
                                        ))
                                        .labelsHidden()
                                    }
                                    Text("\(rule.dailyBudgetMinutes) min/jour")
                                        .font(Theme.Font.caption)
                                        .foregroundStyle(Theme.Color.textSecondary)
                                    Text(statusText(for: rule))
                                        .font(Theme.Font.caption)
                                        .foregroundStyle(remainingMinutes(for: rule) > 0 ? Theme.Color.textSecondary : .red)
                                }
                            }
                            .onDelete(perform: deleteRule)
                        }
                    }
                }
            }
            .navigationTitle("Limites")
            .onAppear {
                if selectedBlocklistID == nil {
                    selectedBlocklistID = blocklists.first?.id
                }
            }
        }
    }

    private func createRule() {
        guard let blocklistID = selectedBlocklistID else { return }
        modelContext.insert(DailyLimitRule(name: name, blocklistID: blocklistID, dailyBudgetMinutes: minutes))
        try? modelContext.save()
        name = ""
    }

    private func deleteRule(at offsets: IndexSet) {
        for offset in offsets {
            modelContext.delete(rules[offset])
        }
        try? modelContext.save()
    }

    private func statusText(for rule: DailyLimitRule) -> String {
        let consumed = consumedMinutes(for: rule)
        let remaining = max(0, rule.dailyBudgetMinutes - consumed)
        if remaining == 0 {
            return "Budget atteint aujourd'hui."
        }
        return "\(consumed) min consommées • \(remaining) min restantes aujourd'hui"
    }

    private func remainingMinutes(for rule: DailyLimitRule) -> Int {
        max(0, rule.dailyBudgetMinutes - consumedMinutes(for: rule))
    }

    private func consumedMinutes(for rule: DailyLimitRule) -> Int {
        let todayKey = dateKey(for: .now)
        guard let usage = usages.first(where: { $0.ruleID == rule.id && $0.dateKey == todayKey }) else {
            return 0
        }
        return usage.consumedMinutes
    }

    private func dateKey(for date: Date) -> String {
        let parts = Calendar.current.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", parts.year ?? 0, parts.month ?? 0, parts.day ?? 0)
    }
}
