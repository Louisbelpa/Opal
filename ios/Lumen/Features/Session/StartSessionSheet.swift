import SwiftUI

struct StartSessionSheet: View {
    let onStart: (TimeInterval, Bool) -> Void

    @State private var minutes: Int = 30
    @State private var strict: Bool = false
    private let presets = [15, 30, 60, 90]

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            Capsule()
                .fill(Theme.Color.textSecondary.opacity(0.3))
                .frame(width: 36, height: 4)
                .padding(.top, Theme.Spacing.sm)

            Text("Nouvelle session")
                .font(Theme.Font.titleM)
                .foregroundStyle(Theme.Color.textPrimary)

            HStack(spacing: Theme.Spacing.sm) {
                ForEach(presets, id: \.self) { p in
                    Button {
                        minutes = p
                    } label: {
                        Text("\(p) min")
                            .font(Theme.Font.bodyM.weight(.semibold))
                            .padding(.horizontal, Theme.Spacing.md)
                            .padding(.vertical, Theme.Spacing.sm)
                            .background(minutes == p ? Theme.Color.accentPrimary : Theme.Color.surfaceElevated)
                            .foregroundStyle(minutes == p ? .white : Theme.Color.textPrimary)
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }

            Toggle(isOn: $strict) {
                VStack(alignment: .leading) {
                    Text("Mode strict")
                        .font(Theme.Font.bodyM.weight(.semibold))
                        .foregroundStyle(Theme.Color.textPrimary)
                    Text("Impossible d'arrêter avant la fin.")
                        .font(Theme.Font.caption)
                        .foregroundStyle(Theme.Color.textSecondary)
                }
            }
            .tint(Theme.Color.accentPrimary)
            .padding(Theme.Spacing.md)
            .background(Theme.Color.surfaceElevated)
            .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.md))

            PrimaryButton(title: "Lancer", icon: "play.fill") {
                onStart(TimeInterval(minutes * 60), strict)
            }
            Spacer(minLength: Theme.Spacing.lg)
        }
        .padding(Theme.Spacing.lg)
        .background(Theme.Color.surfaceBase)
    }
}
