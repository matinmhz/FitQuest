import SwiftUI

struct SportsView: View {
    @Environment(SportsStore.self) private var store
    @State private var sport: Sport?
    var body: some View {
        PageContent {
            SectionHeader(title: "Find your game", subtitle: "Try a skill. Enjoy the effort. Play your way.")
            SportsProgressCard(childID: store.selectedChild.id)
            Picker("Sport", selection: $sport) {
                Text("All sports").tag(Optional<Sport>.none)
                ForEach(Sport.allCases) { Text($0.rawValue).tag(Optional($0)) }
            }.pickerStyle(.menu)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 140), spacing: 12)], spacing: 12) {
                ForEach(Sport.allCases) { item in
                    Button { sport = sport == item ? nil : item } label: {
                        VStack(spacing: 12) {
                            Image(systemName: item.symbol).font(.largeTitle)
                            Text(item.rawValue).font(FitQuestTypography.headline)
                        }
                        .frame(maxWidth: .infinity, minHeight: 100)
                        .padding(12)
                        .foregroundStyle(sport == item ? .white : FitQuestColors.ink)
                        .background(sport == item ? FitQuestColors.action : FitQuestColors.mint.opacity(0.18), in: RoundedRectangle(cornerRadius: 24))
                    }.buttonStyle(SportsPressStyle())
                    .accessibilityAddTraits(sport == item ? .isSelected : [])
                }
            }
            ChallengeSection(sport: sport)
            SectionHeader(title: "Build your skills", subtitle: "Step-by-step basketball coaching cards")
            let tutorials = store.tutorials.filter { sport == nil || $0.sport == sport }
            ForEach(tutorials) { tutorial in
                NavigationLink {
                    TutorialDetailView(tutorial: tutorial)
                } label: {
                    VStack(alignment: .leading, spacing: 8) {
                        Label(tutorial.title, systemImage: tutorial.sport.symbol).font(FitQuestTypography.title)
                        Text("\(tutorial.sport.rawValue) • \(tutorial.difficulty)").font(.caption)
                        Text(tutorial.description).font(.subheadline)
                    }.foregroundStyle(FitQuestColors.ink).modifier(CardSurface(color: FitQuestColors.sky.opacity(0.13)))
                }.buttonStyle(SportsPressStyle())
            }
            if tutorials.isEmpty { Text("Try the challenges above. More sport-specific tutorials can be added after coaching review.").font(.subheadline) }
            SectionHeader(title: "Sports highlights", subtitle: "Original local stories • No streaming service connected")
            ForEach(store.highlights) { highlight in
                NavigationLink {
                    PageContent {
                        Text(highlight.title).font(FitQuestTypography.hero)
                        Text(highlight.category).font(.caption)
                        Text(highlight.summary)
                        Text("Video links will appear only after source authorization and age-appropriateness review.").font(.footnote)
                    }.navigationTitle("Highlight").fitQuestInlineTitle()
                } label: {
                    VStack(alignment: .leading, spacing: 10) {
                        Label(highlight.title, systemImage: "sportscourt.fill").font(FitQuestTypography.headline)
                        Text(highlight.category).font(.caption)
                    }.foregroundStyle(FitQuestColors.ink).modifier(CardSurface(color: FitQuestColors.yellow.opacity(0.18)))
                }.buttonStyle(SportsPressStyle())
            }
            NavigationLink { PrivateGalleryView() } label: {
                Label("My private training clips", systemImage: "lock.rectangle.stack").font(FitQuestTypography.headline)
                    .modifier(CardSurface())
            }
            NavigationLink { RewardsView(childID: store.selectedChild.id) } label: {
                Label("Completed quests & achievements", systemImage: "medal.fill").font(FitQuestTypography.headline)
            }
        }.navigationTitle("Sports").fitQuestInlineTitle()
    }
}

struct ChallengeSection: View {
    @Environment(SportsStore.self) private var store
    var sport: Sport? = nil
    var preview = false
    var body: some View {
        let challenges = store.challenges.filter { sport == nil || $0.sport == sport }
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader(title: "Your next challenge", subtitle: "Small steps build big confidence")
            ForEach(preview ? Array(challenges.prefix(3)) : challenges) { challenge in
                NavigationLink { ChallengeDetailView(challenge: challenge) } label: {
                    HStack(alignment: .top, spacing: 14) {
                        Image(systemName: challenge.sport.symbol).font(.title).accessibilityHidden(true)
                        VStack(alignment: .leading, spacing: 7) {
                            Text(challenge.title).font(FitQuestTypography.headline)
                            Text("\(challenge.sport.rawValue) • +\(challenge.xp) XP").font(.subheadline)
                            if store.completed(for: store.selectedChild.id).contains(challenge.id) {
                                Label("Completed", systemImage: "checkmark.seal.fill").font(.caption.bold())
                            }
                        }
                    }.foregroundStyle(FitQuestColors.ink).modifier(CardSurface())
                }.buttonStyle(SportsPressStyle())
            }
        }
    }
}
struct ChallengeDetailView: View {
    @Environment(SportsStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let challenge: SportsChallenge
    @State private var errorMessage: String?
    @State private var celebrated = false
    var body: some View {
        let done = store.completed(for: store.selectedChild.id).contains(challenge.id)
        PageContent {
            Image(systemName: done ? "medal.fill" : challenge.sport.symbol)
                .font(.system(size: 64)).foregroundStyle(FitQuestColors.action)
                .scaleEffect(celebrated && !reduceMotion ? 1.1 : 1).accessibilityHidden(true)
            Text(challenge.title).font(FitQuestTypography.hero)
            ProgressPill(text: "\(challenge.sport.rawValue) • +\(challenge.xp) XP")
            Text(challenge.instructions)
            Label("Choose a safe space with a trusted adult's help. Go at your pace and stop if anything hurts.", systemImage: "shield.lefthalf.filled")
                .font(.callout).modifier(CardSurface(color: FitQuestColors.mint.opacity(0.15)))
            PrimaryButton(title: done ? "Challenge completed!" : "I finished this challenge", symbol: done ? "checkmark.seal.fill" : "star.fill") {
                do {
                    try store.complete(challenge.id, as: store.identity(isParent: false))
                    withAnimation(reduceMotion ? nil : .spring(response: 0.3)) { celebrated = true }
                } catch { errorMessage = error.localizedDescription }
            }.disabled(done)
            if done { Text("Nice effort! Your XP and achievements are updated everywhere.").font(FitQuestTypography.headline) }
            if let errorMessage { Text(errorMessage) }
            SportsProgressCard(childID: store.selectedChild.id)
        }.navigationTitle("Sports challenge").fitQuestInlineTitle()
    }
}
struct TutorialDetailView: View {
    let tutorial: SkillTutorial
    var body: some View {
        PageContent {
            Text(tutorial.title).font(FitQuestTypography.hero)
            ProgressPill(text: "\(tutorial.sport.rawValue) • \(tutorial.difficulty)", color: FitQuestColors.sky)
            Text(tutorial.description)
            ForEach(Array(tutorial.instructions.enumerated()), id: \.offset) { step in
                Label("\(step.offset + 1). \(step.element)", systemImage: "checkmark.circle")
                    .modifier(CardSurface())
            }
            Label(tutorial.safetyGuidance, systemImage: "shield.fill")
                .modifier(CardSurface(color: FitQuestColors.mint.opacity(0.15)))
            Text("Practice with your coach or a trusted adult. Video attachment: none.").font(.footnote)
        }.navigationTitle("Skill tutorial").fitQuestInlineTitle()
    }
}
struct PrivateGalleryView: View {
    var body: some View {
        PageContent {
            SportsEmptyCard(title: "Your game, your space", message: "No training clips have been added. This private gallery concept has no upload or sharing controls.", symbol: "lock.rectangle.stack")
            Text("A parent-approved media model and secure storage are required before importing clips. There are no public profiles or public uploads.")
        }.navigationTitle("Private clips").fitQuestInlineTitle()
    }
}
