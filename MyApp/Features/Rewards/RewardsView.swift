import SwiftUI

struct RewardsView: View {
    @Environment(SportsStore.self) private var store
    let childID: String
    var body: some View {
        PageContent {
            SectionHeader(title: "Celebrate your effort", subtitle: "Skills grow one practice at a time")
            SportsProgressCard(childID: childID)
            BadgeCard(title: "First Play", description: "Complete your first sports challenge.", earned: !store.completed(for: childID).isEmpty)
            BadgeCard(title: "Skill Builder", description: "Complete three different sports challenges.", earned: store.completed(for: childID).count >= 3)
            BadgeCard(title: "All-round Player", description: "Complete every available challenge.", earned: store.completed(for: childID).count == store.challenges.count)
            SectionHeader(title: "Completed quests")
            let completed = store.challenges.filter { store.completed(for: childID).contains($0.id) }
            ForEach(completed) { challenge in
                Label("\(challenge.title) • \(challenge.xp) XP", systemImage: "checkmark.seal.fill")
                    .modifier(CardSurface())
            }
            if completed.isEmpty { Text("Your first completed challenge will appear here.") }
            NavigationLink { AvatarStudioView(isParent: false) } label: { Label("Open Avatar Studio", systemImage: "person.crop.circle") }
        }.navigationTitle("Rewards").fitQuestInlineTitle()
    }
}
private struct BadgeCard: View {
    let title: String
    let description: String
    let earned: Bool
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(title, systemImage: earned ? "medal.fill" : "medal").font(FitQuestTypography.title)
            Text(description)
            Text(earned ? "Earned — great effort!" : "Ready when you are").font(.caption.bold())
        }.modifier(CardSurface(color: earned ? FitQuestColors.yellow.opacity(0.2) : .white))
    }
}
