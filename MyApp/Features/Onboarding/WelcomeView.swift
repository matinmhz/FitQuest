import SwiftUI

struct WelcomeView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var appeared = false
    let onContinue: () -> Void

    var body: some View {
        PageContent {
            HStack(spacing: 10) {
                Image(systemName: "bolt.shield.fill").foregroundStyle(FitQuestColors.action)
                Text("FitQuest").foregroundStyle(FitQuestColors.ink)
                Text("KIDS").font(FitQuestTypography.caption)
                    .padding(8).background(FitQuestColors.yellow, in: Capsule())
            }
            .font(FitQuestTypography.title)
            .frame(maxWidth: .infinity)
            .padding(.top, 20)

            VStack(spacing: 22) {
                ProgressPill(text: "Small steps. Big adventures.", symbol: "sparkles", color: FitQuestColors.mint)
                MascotView(size: 270)
                    .rotationEffect(.degrees(appeared ? 0 : -7))
                Text("Your game. Your team. Your next adventure.")
                    .font(FitQuestTypography.hero)
                    .multilineTextAlignment(.center)
                Text("Build sports skills, find your next practice, and stay close to your club. Every player belongs.")
                    .font(FitQuestTypography.body)
                    .foregroundStyle(FitQuestColors.secondaryText)
                    .multilineTextAlignment(.center)
            }
            .padding(.vertical, 16)
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared ? 0 : 12)

            PrimaryButton(title: "Let's Go!", action: onContinue)
            Label("Built for curiosity. Made for families.", systemImage: "heart.fill")
                .font(FitQuestTypography.caption)
                .foregroundStyle(FitQuestColors.secondaryText)
                .frame(maxWidth: .infinity)
                .multilineTextAlignment(.center)
        }
        #if os(iOS)
        .toolbar(.hidden, for: .navigationBar)
        #endif
        .onAppear {
            withAnimation(reduceMotion ? nil : .easeOut(duration: 0.55)) {
                appeared = true
            }
        }
    }
}

struct RoleSelectionCard: View {
    let title: String
    let subtitle: String
    let isChild: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    if isChild {
                        MascotView(size: 100)
                    } else {
                        Image(systemName: "person.2.fill")
                            .font(.system(size: 44))
                            .foregroundStyle(FitQuestColors.action)
                            .frame(width: 100, height: 91)
                            .background(FitQuestColors.mint.opacity(0.2), in: RoundedRectangle(cornerRadius: 28))
                    }
                    Spacer()
                    Image(systemName: "arrow.up.right").font(.title2.bold())
                }
                Text(title).font(FitQuestTypography.title)
                Text(subtitle).font(FitQuestTypography.body).foregroundStyle(FitQuestColors.secondaryText)
            }
            .modifier(CardSurface(color: isChild ? FitQuestColors.purple.opacity(0.10) : .white))
            .foregroundStyle(FitQuestColors.ink)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
    }
}

struct RoleSelectionView: View {
    let onSelect: (DemoRole) -> Void

    var body: some View {
        PageContent {
            ProgressPill(text: "CHOOSE YOUR PATH", symbol: "map.fill", color: FitQuestColors.mint)
            Text("Who's joining the adventure?").font(FitQuestTypography.hero)
            Text("Your own space to explore, grow, and cheer each other on.")
                .font(FitQuestTypography.body).foregroundStyle(FitQuestColors.secondaryText)
            RoleSelectionCard(title: "I'm a Kid", subtitle: "Let's find your next little adventure.", isChild: true) { onSelect(.child) }
            RoleSelectionCard(title: "I'm a Parent", subtitle: "A thoughtful view of your family's journey.", isChild: false) { onSelect(.parent) }
            Text("DEMO ONLY • Choosing a role is not authentication. Explore fictional profiles; no account or real child data is used.")
                .font(.footnote).foregroundStyle(FitQuestColors.secondaryText)
        }
        .navigationTitle("Meet FitQuest")
        .fitQuestInlineTitle()
    }
}

#Preview("Welcome") { NavigationStack { WelcomeView {} } }
#Preview("Choose a role") { NavigationStack { RoleSelectionView { _ in } } }
