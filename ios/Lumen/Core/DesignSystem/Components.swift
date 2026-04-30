import SwiftUI

struct PrimaryButton: View {
    let title: String
    var icon: String? = nil
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                if let icon { Image(systemName: icon) }
                Text(title).font(Theme.Font.titleM)
            }
            .frame(maxWidth: .infinity, minHeight: 56)
            .foregroundStyle(.white)
            .background(Theme.Color.dawn)
            .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.lg))
            .shadow(color: .black.opacity(0.08), radius: 16, y: 8)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(.isButton)
    }
}

struct SecondaryButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(Theme.Font.titleM)
                .frame(maxWidth: .infinity, minHeight: 56)
                .foregroundStyle(Theme.Color.textPrimary)
                .background(Theme.Color.surfaceElevated)
                .overlay(
                    RoundedRectangle(cornerRadius: Theme.Radius.lg)
                        .stroke(Theme.Color.textSecondary.opacity(0.2), lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.lg))
        }
        .buttonStyle(.plain)
    }
}

struct Card<Content: View>: View {
    @ViewBuilder var content: Content
    var body: some View {
        content
            .padding(Theme.Spacing.lg)
            .background(Theme.Color.surfaceElevated)
            .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.lg))
            .shadow(color: .black.opacity(0.06), radius: 16, y: 4)
    }
}

struct TimerRing: View {
    let progress: Double
    let label: String
    let sublabel: String

    var body: some View {
        ZStack {
            Circle()
                .stroke(Theme.Color.textSecondary.opacity(0.12), lineWidth: 14)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(Theme.Color.dawn, style: StrokeStyle(lineWidth: 14, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: 0.8), value: progress)
            VStack(spacing: Theme.Spacing.xs) {
                Text(label)
                    .font(Theme.Font.displayXL)
                    .monospacedDigit()
                    .foregroundStyle(Theme.Color.textPrimary)
                Text(sublabel)
                    .font(Theme.Font.caption)
                    .foregroundStyle(Theme.Color.textSecondary)
            }
        }
        .frame(width: 280, height: 280)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(sublabel) \(label)")
    }
}

struct GemBadge: View {
    let amount: Int
    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            Image(systemName: "diamond.fill")
                .foregroundStyle(Theme.Color.accentPrimary)
            Text("\(amount)")
                .font(Theme.Font.titleM)
                .monospacedDigit()
                .foregroundStyle(Theme.Color.textPrimary)
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.vertical, Theme.Spacing.sm)
        .background(Theme.Color.surfaceElevated)
        .clipShape(Capsule())
    }
}
