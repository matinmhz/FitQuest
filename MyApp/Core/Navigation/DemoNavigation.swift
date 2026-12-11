import SwiftUI

enum DemoRole { case child, parent }
enum ChildTab: Hashable { case home, sports, schedule, club, messages }
enum ParentTab: Hashable { case home, schedule, club, messages, profile }

/// Demo role selection is presentation, not authentication.
struct ChildTabs: View {
    @State private var selection: ChildTab = .home
    let onExit: () -> Void
    var body: some View {
        TabView(selection: $selection) {
            NavigationStack { ChildHomeView(onExit: onExit, openSchedule: { selection = .schedule }, openMessages: { selection = .messages }) }
                .tabItem { Label("Home", systemImage: "house.fill") }.tag(ChildTab.home)
            NavigationStack { SportsView() }
                .tabItem { Label("Sports", systemImage: "basketball.fill") }.tag(ChildTab.sports)
            NavigationStack { ScheduleView(isParent: false) }
                .tabItem { Label("Schedule", systemImage: "calendar") }.tag(ChildTab.schedule)
            NavigationStack { ClubView(isParent: false) }
                .tabItem { Label("Club", systemImage: "sportscourt.fill") }.tag(ChildTab.club)
            NavigationStack { MessagesView(isParent: false) }
                .tabItem { Label("Messages", systemImage: "bubble.left.and.bubble.right.fill") }.tag(ChildTab.messages)
        }
    }
}
struct ParentTabs: View {
    @State private var selection: ParentTab = .home
    let onExit: () -> Void
    var body: some View {
        TabView(selection: $selection) {
            NavigationStack { ParentHomeView(openSchedule: { selection = .schedule }, openMessages: { selection = .messages }) }
                .tabItem { Label("Home", systemImage: "house.fill") }.tag(ParentTab.home)
            NavigationStack { ScheduleView(isParent: true) }
                .tabItem { Label("Schedule", systemImage: "calendar") }.tag(ParentTab.schedule)
            NavigationStack { ClubView(isParent: true) }
                .tabItem { Label("Club", systemImage: "sportscourt.fill") }.tag(ParentTab.club)
            NavigationStack { MessagesView(isParent: true) }
                .tabItem { Label("Messages", systemImage: "bubble.left.and.bubble.right.fill") }.tag(ParentTab.messages)
            NavigationStack { DemoProfileView(isParent: true, onExit: onExit) }
                .tabItem { Label("Profile", systemImage: "person.crop.circle.fill") }.tag(ParentTab.profile)
        }
    }
}
struct DemoProfileView: View {
    @Environment(SportsStore.self) private var store
    let isParent: Bool
    let onExit: () -> Void
    @State private var resetting = false
    @State private var errorMessage: String?
    var body: some View {
        PageContent {
            SectionHeader(title: isParent ? "Sam's family team" : "\(store.selectedChild.name)'s player profile")
            if isParent {
                LinkedChildPicker()
                ForEach(store.children) { child in
                    VStack(alignment: .leading, spacing: 8) {
                        Label("\(child.name), age \(child.age)", systemImage: store.avatar(for: child.id)).font(FitQuestTypography.headline)
                        Text("Linked to Sam • Fictional demo profile").font(.footnote)
                        Button("View \(child.name)'s family dashboard") { store.selectedChildID = child.id }
                    }.modifier(CardSurface())
                }
                Text("Select a child here before switching to Child Mode. Real account linking requires authenticated parent consent.").font(.footnote)
            }
            SportsProgressCard(childID: store.selectedChild.id)
            NavigationLink { AvatarStudioView(isParent: isParent) } label: { Label("Avatar Studio", systemImage: "person.crop.circle.badge.checkmark") }
            VStack(alignment: .leading, spacing: 12) {
                Label("Fictional local demo", systemImage: "info.circle").font(FitQuestTypography.headline)
                Text("Schedules, messages, sports progress, and avatars save on this device. Nothing is sent to another device. Use fictional details only.")
                Text("Choosing a role is not authentication. A production app needs secure accounts and verified parent-child relationships.")
            }.modifier(CardSurface())
            if let errorMessage { Text(errorMessage) }
            SecondaryButton(title: "Switch role", action: onExit)
            if isParent {
                Button("Reset sports demo", role: .destructive) { resetting = true }.frame(minHeight: 44)
            }
        }
        .navigationTitle("Profile").fitQuestInlineTitle()
        .confirmationDialog("Reset local sports demo?", isPresented: $resetting, titleVisibility: .visible) {
            Button("Reset demo", role: .destructive) {
                do { try store.resetDemo(as: SportsFixtures.parent) }
                catch { errorMessage = error.localizedDescription }
            }
        } message: {
            Text("Removes only this demo's sports events, messages, progress, and avatar choices. Legacy records and other app data are not touched.")
        }
    }
}
struct AvatarStudioView: View {
    @Environment(SportsStore.self) private var store
    let isParent: Bool
    @State private var errorMessage: String?
    var body: some View {
        PageContent {
            SectionHeader(title: "Make it yours", subtitle: "Choose \(store.selectedChild.name)'s sports badge")
            Image(systemName: store.avatar(for: store.selectedChild.id))
                .font(.system(size: 80)).foregroundStyle(FitQuestColors.action)
                .padding(32).background(FitQuestColors.mint.opacity(0.2), in: Circle())
                .accessibilityLabel("Current avatar: \(name(store.avatar(for: store.selectedChild.id)))")
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 120))], spacing: 16) {
                ForEach(SportsStore.avatarSymbols, id: \.self) { symbol in
                    Button {
                        do { try store.setAvatar(symbol, childID: store.selectedChild.id, as: store.identity(isParent: isParent)) }
                        catch { errorMessage = error.localizedDescription }
                    } label: {
                        VStack(spacing: 12) {
                            Image(systemName: symbol).font(.largeTitle)
                            Text(name(symbol)).font(.caption)
                            if store.avatar(for: store.selectedChild.id) == symbol { Image(systemName: "checkmark.circle.fill") }
                        }.frame(maxWidth: .infinity, minHeight: 100).padding()
                            .background(FitQuestColors.yellow.opacity(0.18), in: RoundedRectangle(cornerRadius: 22))
                    }.buttonStyle(SportsPressStyle())
                    .accessibilityLabel(name(symbol))
                    .accessibilityValue(store.avatar(for: store.selectedChild.id) == symbol ? "Selected" : "")
                }
            }
            if let errorMessage { Text(errorMessage) }
            Text("Your selection saves automatically on this device.").font(.footnote)
        }.navigationTitle("Avatar Studio").fitQuestInlineTitle()
    }
    private func name(_ symbol: String) -> String {
        ["basketball.fill": "Basketball", "soccerball": "Football", "star.fill": "Star", "bolt.fill": "Lightning", "figure.badminton": "Badminton"][symbol] ?? "Sports badge"
    }
}
