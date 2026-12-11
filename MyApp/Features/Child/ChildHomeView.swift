import SwiftUI

struct ChildHomeView: View {
    @Environment(SportsStore.self) private var store
    let onExit: () -> Void
    let openSchedule: () -> Void
    let openMessages: () -> Void
    var body: some View {
        PageContent {
            ChildHomeHeader(onExit: onExit)
            SportsMascotHero()
            SportsProgressCard(childID: store.selectedChild.id)
            ViewThatFits(in: .horizontal) {
                HStack {
                    SecondaryButton(title: "My schedule", action: openSchedule)
                    SecondaryButton(title: "Message family", action: openMessages)
                }
                VStack {
                    SecondaryButton(title: "My schedule", action: openSchedule)
                    SecondaryButton(title: "Message family", action: openMessages)
                }
            }
            UpcomingSportsSection(isParent: false)
            ChallengeSection(preview: true)
            ClubAnnouncementsSection(isParent: false, preview: true)
            DemoNotice()
        }.navigationTitle("Let's play").fitQuestInlineTitle()
    }
}

struct ChildHomeHeader: View {
    @Environment(SportsStore.self) private var store
    let onExit: () -> Void
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                NavigationLink { RewardsView(childID: store.selectedChild.id) } label: {
                    Label("Rewards", systemImage: "star.fill").font(FitQuestTypography.headline).padding(12)
                        .background(FitQuestColors.yellow.opacity(0.3), in: Capsule())
                }
                Spacer()
                NavigationLink { AvatarStudioView(isParent: false) } label: {
                    Image(systemName: store.avatar(for: store.selectedChild.id)).font(.title2).frame(width: 48, height: 48)
                }.accessibilityLabel("Avatar Studio")
                NavigationLink { DemoProfileView(isParent: false, onExit: onExit) } label: {
                    Image(systemName: "person.crop.circle.fill").font(.title).frame(width: 48, height: 48)
                }.accessibilityLabel("Profile and role selection")
            }
            Text("Hey \(store.selectedChild.name)! Ready to play?").font(FitQuestTypography.hero)
        }
    }
}

private struct SportsMascotHero: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var cheering = false
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 10) {
                    ProgressPill(text: "YOUR TEAM STARTS HERE", symbol: "bolt.fill", color: FitQuestColors.yellow)
                    Text(cheering ? "You've got this!" : "Big dreams.\nOne play at a time.").font(FitQuestTypography.title)
                    Text("Try a skill, cheer a teammate, enjoy the game.").font(.subheadline)
                }
                if !typeSize.isAccessibilitySize {
                    MascotView(size: 115).rotationEffect(.degrees(cheering && !reduceMotion ? 8 : 0))
                }
            }
            Button("Get a cheer", systemImage: "hands.clap.fill") {
                withAnimation(reduceMotion ? nil : .spring(response: 0.35)) { cheering.toggle() }
            }.font(FitQuestTypography.headline).frame(minHeight: 44)
        }.modifier(CardSurface(color: FitQuestColors.mint.opacity(0.17)))
    }
}
