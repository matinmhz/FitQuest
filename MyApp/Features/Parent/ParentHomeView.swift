import SwiftUI

struct ParentHomeView: View {
    @Environment(SportsStore.self) private var store
    let openSchedule: () -> Void
    let openMessages: () -> Void
    @State private var addingTraining = false
    @State private var addingEvent = false
    var body: some View {
        PageContent {
            SectionHeader(title: "Hello, Sam!", subtitle: "Your family's sport, all in one place")
            LinkedChildPicker()
            Label("\(store.selectedChild.name) • Age \(store.selectedChild.age)", systemImage: store.avatar(for: store.selectedChild.id))
                .font(FitQuestTypography.title)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 145))], spacing: 12) {
                SecondaryButton(title: "Add Training") { addingTraining = true }
                SecondaryButton(title: "Add Event") { addingEvent = true }
                SecondaryButton(title: "View Schedule", action: openSchedule)
                SecondaryButton(title: "Open Messages", action: openMessages)
            }
            UpcomingSportsSection(isParent: true)
            if store.snapshot.notificationsEnabled { ClubAnnouncementsSection(isParent: true, preview: true) }
            SectionHeader(title: "\(store.selectedChild.name)'s progress")
            SportsProgressCard(childID: store.selectedChild.id)
            SectionHeader(title: "Latest conversations")
            ForEach(Array(store.conversations(for: SportsFixtures.parent).prefix(3))) { conversation in
                NavigationLink { MessageThreadView(conversationID: conversation.id, actor: SportsFixtures.parent) } label: {
                    ConversationRow(conversation: conversation, actor: SportsFixtures.parent)
                }.buttonStyle(SportsPressStyle())
            }
            DemoNotice()
        }
        .navigationTitle("Family home").fitQuestInlineTitle()
        .sheet(isPresented: $addingTraining) { EventEditorView(childID: store.selectedChild.id, type: .training) }
        .sheet(isPresented: $addingEvent) { EventEditorView(childID: store.selectedChild.id, type: .other) }
    }
}
