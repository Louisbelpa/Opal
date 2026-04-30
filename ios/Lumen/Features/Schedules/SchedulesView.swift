import SwiftUI
import SwiftData

struct SchedulesView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var schedules: [Schedule]
    @Query(sort: \Blocklist.name, order: .forward) private var blocklists: [Blocklist]
    @State private var isPresentingCreator = false
    @State private var scheduleEngine = ScheduleEngine()

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.Color.surfaceBase.ignoresSafeArea()
                if blocklists.isEmpty {
                    EmptyState(
                        symbol: "square.stack.3d.up.slash",
                        title: "Aucune liste de blocage",
                        subtitle: "Crée d'abord une liste de blocage, puis ajoute une plage récurrente."
                    )
                } else if schedules.isEmpty {
                    VStack(spacing: Theme.Spacing.md) {
                        EmptyState(
                            symbol: "calendar.badge.plus",
                            title: "Aucune plage planifiée",
                            subtitle: "Ajoute une plage récurrente pour activer le blocage automatiquement."
                        )
                        PrimaryButton(title: "Ajouter une plage", icon: "plus") {
                            isPresentingCreator = true
                        }
                        .padding(.horizontal, Theme.Spacing.lg)
                    }
                } else {
                    List {
                        Section {
                            Text("En cas de chevauchement, le blocage reste actif jusqu'à la fin de la dernière plage.")
                                .font(Theme.Font.caption)
                                .foregroundStyle(Theme.Color.textSecondary)
                        }
                        ForEach(schedules) { s in
                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text(s.name).font(Theme.Font.titleM)
                                    Spacer()
                                    Toggle("", isOn: Binding(
                                        get: { s.isEnabled },
                                        set: {
                                            s.isEnabled = $0
                                            try? modelContext.save()
                                            try? scheduleEngine.syncSchedules(context: modelContext)
                                        }
                                    ))
                                    .labelsHidden()
                                }
                                Text("\(humanRange(s)) • \(weekdayLabels(s.weekdays))")
                                    .font(Theme.Font.caption)
                                    .foregroundStyle(Theme.Color.textSecondary)
                            }
                        }
                        .onDelete(perform: delete)
                    }
                }
            }
            .navigationTitle("Plages")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { isPresentingCreator = true } label: { Image(systemName: "plus") }
                        .disabled(blocklists.isEmpty)
                }
            }
            .sheet(isPresented: $isPresentingCreator) {
                ScheduleEditorView(blocklists: blocklists) {
                    try? scheduleEngine.syncSchedules(context: modelContext)
                }
            }
        }
    }

    private func humanRange(_ s: Schedule) -> String {
        let start = String(format: "%02d:%02d", s.startMinute / 60, s.startMinute % 60)
        let end = String(format: "%02d:%02d", s.endMinute / 60, s.endMinute % 60)
        return "\(start) → \(end)"
    }

    private func weekdayLabels(_ weekdays: [Int]) -> String {
        let labels: [Int: String] = [1: "Dim", 2: "Lun", 3: "Mar", 4: "Mer", 5: "Jeu", 6: "Ven", 7: "Sam"]
        return weekdays
            .sorted()
            .compactMap { labels[$0] }
            .joined(separator: ", ")
    }

    private func delete(at offsets: IndexSet) {
        for offset in offsets {
            modelContext.delete(schedules[offset])
        }
        try? modelContext.save()
        try? scheduleEngine.syncSchedules(context: modelContext)
    }
}

struct EmptyState: View {
    let symbol: String
    let title: String
    let subtitle: String

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            Image(systemName: symbol)
                .font(.system(size: 48))
                .foregroundStyle(Theme.Color.dawn)
            Text(title)
                .font(Theme.Font.titleM)
                .foregroundStyle(Theme.Color.textPrimary)
            Text(subtitle)
                .font(Theme.Font.bodyM)
                .multilineTextAlignment(.center)
                .foregroundStyle(Theme.Color.textSecondary)
                .padding(.horizontal, Theme.Spacing.xl)
        }
    }
}

private struct ScheduleEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    let blocklists: [Blocklist]
    let onSaved: () -> Void

    @State private var name = ""
    @State private var startMinute = 9 * 60
    @State private var endMinute = 17 * 60
    @State private var selectedWeekdays: Set<Int> = [2, 3, 4, 5, 6]
    @State private var blocklistID: UUID?

    var body: some View {
        NavigationStack {
            Form {
                TextField("Nom", text: $name)
                Picker("Liste de blocage", selection: $blocklistID) {
                    ForEach(blocklists) { b in
                        Text(b.name).tag(Optional(b.id))
                    }
                }
                Stepper("Début: \(display(startMinute))", value: $startMinute, in: 0...(23 * 60 + 59), step: 15)
                Stepper("Fin: \(display(endMinute))", value: $endMinute, in: 0...(23 * 60 + 59), step: 15)
                weekdayPicker
            }
            .navigationTitle("Nouvelle plage")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Annuler") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Enregistrer") {
                        save()
                        onSaved()
                        dismiss()
                    }
                    .disabled(name.isEmpty || blocklistID == nil)
                }
            }
            .onAppear {
                blocklistID = blocklists.first?.id
            }
        }
    }

    private var weekdayPicker: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Jours")
            HStack(spacing: 8) {
                ForEach(weekdayOptions, id: \.day) { option in
                    let selected = selectedWeekdays.contains(option.day)
                    Button(option.label) {
                        if selected {
                            selectedWeekdays.remove(option.day)
                        } else {
                            selectedWeekdays.insert(option.day)
                        }
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(selected ? Theme.Color.accentPrimary : Theme.Color.surfaceElevated)
                    .foregroundStyle(selected ? .white : Theme.Color.textPrimary)
                    .clipShape(Capsule())
                }
            }
        }
    }

    private func display(_ minute: Int) -> String {
        String(format: "%02d:%02d", minute / 60, minute % 60)
    }

    private func save() {
        guard let blocklistID else { return }
        let schedule = Schedule(
            name: name,
            weekdays: Array(selectedWeekdays).sorted(),
            startMinute: startMinute,
            endMinute: endMinute,
            isEnabled: true,
            blocklistID: blocklistID
        )
        modelContext.insert(schedule)
        try? modelContext.save()
    }

    private var weekdayOptions: [(day: Int, label: String)] {
        [
            (2, "Lun"), (3, "Mar"), (4, "Mer"), (5, "Jeu"),
            (6, "Ven"), (7, "Sam"), (1, "Dim")
        ]
    }
}
