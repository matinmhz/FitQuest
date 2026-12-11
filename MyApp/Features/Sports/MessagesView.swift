import SwiftUI

struct MessagesView: View {
    @Environment(SportsStore.self) private var store
    let isParent: Bool
    @State private var search = ""
    var body: some View {
        let actor = store.identity(isParent: isParent)
        let conversations = store.conversations(for: actor).filter {
            search.isEmpty || $0.title.localizedCaseInsensitiveContains(search)
        }
        PageContent {
            SectionHeader(title: isParent ? "Stay in the loop" : "Your family, one tap away",
                          subtitle: isParent ? "Authorized demo conversations" : "Only your linked parent can chat with you.")
            LocalMessagingNotice()
            if conversations.isEmpty {
                SportsEmptyCard(title: "No conversations found", message: "Try another search. New people cannot be discovered in this demo.", symbol: "bubble.left")
            }
            ForEach(conversations) { conversation in
                NavigationLink {
                    MessageThreadView(conversationID: conversation.id, actor: actor)
                } label: {
                    ConversationRow(conversation: conversation, actor: actor)
                }.buttonStyle(SportsPressStyle())
            }
        }
        .searchable(text: $search, prompt: "Search your conversations")
        .navigationTitle("Messages").fitQuestInlineTitle()
    }
}
struct LocalMessagingNotice: View {
    var body: some View {
        Label("LOCAL DEMO • Messages stay on this device. Fictional parents and coaches cannot receive them. Switch roles to exchange messages with your linked child locally.", systemImage: "lock.shield")
            .font(.footnote).foregroundStyle(FitQuestColors.secondaryText)
    }
}
struct ConversationRow: View {
    @Environment(SportsStore.self) private var store
    let conversation: Conversation
    let actor: DemoIdentity
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: conversation.conversationType == .approvedGroup ? "person.3.fill" : "person.crop.circle.fill")
                .font(.title).foregroundStyle(FitQuestColors.action).accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 6) {
                Text(conversation.title).font(FitQuestTypography.headline)
                if let last = store.messages(in: conversation.id, as: actor).last {
                    Text(last.content).lineLimit(2).font(.subheadline).foregroundStyle(FitQuestColors.secondaryText)
                    Text(last.sentAt, format: .dateTime.month().day().hour().minute()).font(.caption)
                }
                let count = store.unreadCount(conversation.id, as: actor)
                if count > 0 { Label("\(count) unread", systemImage: "circle.fill").font(.caption.bold()).foregroundStyle(FitQuestColors.action) }
            }
        }.modifier(CardSurface()).foregroundStyle(FitQuestColors.ink)
    }
}
struct MessageThreadView: View {
    @Environment(SportsStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let conversationID: String
    let actor: DemoIdentity
    @State private var draft = ""
    @State private var errorMessage: String?
    @State private var reported = false
    private var conversation: Conversation? { store.conversations(for: actor).first { $0.id == conversationID } }
    private var messages: [Message] { store.messages(in: conversationID, as: actor) }
    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: 16) {
                    LocalMessagingNotice().padding(.bottom, 8)
                    ForEach(messages) { message in
                        MessageBubble(message: message, isOwn: message.senderID == actor.id) {
                            do { try store.report(messageID: message.id, as: actor); reported = true }
                            catch { errorMessage = error.localizedDescription }
                        }.id(message.id)
                    }
                    if messages.isEmpty { Text("Start your local conversation.") }
                }.padding()
            }
            .background { AppBackground() }
            .scrollDismissesKeyboard(.interactively)
            .safeAreaInset(edge: .bottom) {
                VStack(alignment: .leading, spacing: 8) {
                    if let errorMessage { Text(errorMessage).font(.footnote).foregroundStyle(FitQuestColors.action) }
                    if conversation?.isReadOnly == false {
                        HStack(alignment: .bottom) {
                            TextField("Message", text: $draft, axis: .vertical).lineLimit(1...5)
                                .padding(12).background(FitQuestColors.background, in: RoundedRectangle(cornerRadius: 18))
                                .accessibilityLabel("Message text")
                            Button {
                                do {
                                    try store.send(draft, to: conversationID, as: actor)
                                    draft = ""
                                    errorMessage = nil
                                } catch { errorMessage = error.localizedDescription }
                            } label: {
                                Image(systemName: "arrow.up.circle.fill").font(.largeTitle).frame(width: 48, height: 48)
                            }
                            .accessibilityLabel("Send local demo message")
                            .disabled(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                        }
                    } else {
                        Text("Read-only sample • Authenticated club staff messaging is not connected.").font(.footnote)
                    }
                }.padding().background(.regularMaterial)
            }
            .onChange(of: messages.map(\.id), initial: true) { _, ids in
                withAnimation(reduceMotion ? nil : .easeOut(duration: 0.2)) { proxy.scrollTo(ids.last, anchor: .bottom) }
                do { try store.markRead(conversationID, as: actor) } catch { errorMessage = error.localizedDescription }
            }
        }
        .navigationTitle(conversation?.title ?? "Conversation").fitQuestInlineTitle()
        .alert("Report saved on this device", isPresented: $reported) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("No moderation service is connected. If a message worries you, speak to your parent or a trusted adult.")
        }
    }
}
struct MessageBubble: View {
    @Environment(SportsStore.self) private var store
    let message: Message
    let isOwn: Bool
    let report: () -> Void
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(store.displayName(message.senderID)).font(.caption.bold())
            Text(message.content).textSelection(.enabled)
            Text("\(message.sentAt.formatted(date: .abbreviated, time: .shortened)) • Local only").font(.caption)
        }
        .padding(16)
        .foregroundStyle(isOwn ? .white : FitQuestColors.ink)
        .background(isOwn ? FitQuestColors.action : .white, in: RoundedRectangle(cornerRadius: 20))
        .frame(maxWidth: .infinity, alignment: isOwn ? .trailing : .leading)
        .contextMenu { Button("Report message", systemImage: "flag", action: report) }
        .accessibilityElement(children: .combine)
        .accessibilityAction(named: "Report message", report)
    }
}
