import SwiftUI

struct PrimaryButton: View {
    let title: String
    var symbol = "arrow.right"
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                Text(title)
                Spacer(minLength: 12)
                Image(systemName: symbol)
            }
            .font(FitQuestTypography.headline)
            .padding(20)
            .frame(minHeight: 56)
            .foregroundStyle(.white)
            .background(FitQuestColors.action.gradient, in: RoundedRectangle(cornerRadius: FitQuestRadius.button))
        }
        .buttonStyle(.plain)
    }
}

struct SecondaryButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title).font(FitQuestTypography.headline)
                .frame(maxWidth: .infinity, minHeight: 52)
                .padding(.horizontal)
                .foregroundStyle(FitQuestColors.action)
                .background(FitQuestColors.purple.opacity(0.1), in: RoundedRectangle(cornerRadius: FitQuestRadius.button))
        }.buttonStyle(.plain)
    }
}

struct SectionHeader: View {
    let title: String
    var subtitle: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title).font(FitQuestTypography.title).accessibilityAddTraits(.isHeader)
            if let subtitle {
                Text(subtitle).font(.subheadline).foregroundStyle(FitQuestColors.secondaryText)
            }
        }
    }
}

struct ProgressPill: View {
    let text: String
    var symbol = "sparkles"
    var color = FitQuestColors.yellow

    var body: some View {
        Label(text, systemImage: symbol)
            .font(FitQuestTypography.caption)
            .padding(.horizontal, 12).padding(.vertical, 8)
            .foregroundStyle(FitQuestColors.ink)
            .background(color.opacity(0.28), in: Capsule())
            .accessibilityElement(children: .combine)
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let symbol: String
    var color = FitQuestColors.mint

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: symbol).font(.title2).foregroundStyle(FitQuestColors.action)
            Text(value).font(FitQuestTypography.title)
            Text(title).font(.subheadline).foregroundStyle(FitQuestColors.secondaryText)
        }
        .modifier(CardSurface(color: color.opacity(0.12)))
        .accessibilityElement(children: .combine)
    }
}

struct QuestCard: View {
    let quest: Quest
    var color = FitQuestColors.mint

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: quest.symbol)
                .font(.system(.title2, design: .rounded, weight: .bold))
                .frame(width: 54, height: 58)
                .background(color.opacity(0.25), in: RoundedRectangle(cornerRadius: 17))
            VStack(alignment: .leading, spacing: 6) {
                Text(quest.title).font(FitQuestTypography.headline)
                Text(quest.subtitle).font(.subheadline).foregroundStyle(FitQuestColors.secondaryText)
                Text("+\(quest.xp) sample XP").font(FitQuestTypography.caption).foregroundStyle(FitQuestColors.action)
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right").font(.caption.bold())
        }
        .modifier(CardSurface())
        .contentShape(RoundedRectangle(cornerRadius: FitQuestRadius.card))
        .accessibilityElement(children: .combine)
    }
}

struct FriendlyEmptyState: View {
    let title: String
    let message: String
    var symbol = "sparkles"
    let onHome: () -> Void

    var body: some View {
        PageContent {
            ProgressPill(text: "A peek at what's next", symbol: "binoculars.fill", color: FitQuestColors.mint)
            Spacer(minLength: 24)
            VStack(spacing: 24) {
                Image(systemName: symbol)
                    .font(.system(size: 56, weight: .medium))
                    .foregroundStyle(FitQuestColors.action)
                    .frame(width: 132, height: 132)
                    .background(FitQuestColors.purple.opacity(0.1), in: RoundedRectangle(cornerRadius: 36))
                    .accessibilityHidden(true)
                Text(title).font(FitQuestTypography.hero)
                Text(message).font(FitQuestTypography.body).foregroundStyle(FitQuestColors.secondaryText)
                Text("Explore sports challenges, your schedule, and your club from the tabs.")
                    .font(.footnote).foregroundStyle(FitQuestColors.secondaryText)
                SecondaryButton(title: "Back to Home", action: onHome)
            }
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
        }
        .navigationTitle(title)
        .fitQuestInlineTitle()
    }
}

struct DemoNotice: View {
    var body: some View {
        Label("LOCAL DEMO • Fictional profiles and club. Changes save on this device.", systemImage: "info.circle")
            .font(FitQuestTypography.caption)
            .foregroundStyle(FitQuestColors.secondaryText)
            .fixedSize(horizontal: false, vertical: true)
    }
}

#Preview {
    PageContent {
        QuestCard(quest: DemoData.dailyQuest)
        StatCard(title: "Play time", value: "45 min", symbol: "figure.play")
        PrimaryButton(title: "Let's Go!") {}
        SecondaryButton(title: "Back to Home") {}
    }
}
