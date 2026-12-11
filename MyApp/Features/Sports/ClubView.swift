import SwiftUI

struct ClubView: View {
    @Environment(SportsStore.self) private var store
    let isParent: Bool
    @State private var errorMessage: String?
    var body: some View {
        PageContent {
            if isParent { LinkedChildPicker() }
            VStack(alignment: .leading, spacing: 16) {
                Label("FICTIONAL DEMO CLUB", systemImage: "sportscourt.fill").font(FitQuestTypography.caption)
                Text(store.club.name).font(FitQuestTypography.hero)
                Text(store.club.description)
                Label(store.club.location, systemImage: "mappin.and.ellipse")
                Label(store.club.trainingVenue, systemImage: "building.2")
                Text(store.club.teamInformation)
                Text(store.club.contactDetails).textSelection(.enabled)
            }.modifier(CardSurface(color: FitQuestColors.mint.opacity(0.14)))
            if isParent {
                Toggle("Show club updates on Home", isOn: Binding(
                    get: { store.snapshot.notificationsEnabled },
                    set: {
                        do { try store.setNotifications($0, as: SportsFixtures.parent) }
                        catch { errorMessage = error.localizedDescription }
                    }))
                Text("Local preference only. Push notifications are not connected.").font(.footnote)
            }
            if let errorMessage { Text(errorMessage) }
            ClubAnnouncementsSection(isParent: isParent)
            UpcomingSportsSection(isParent: isParent)
        }
        .navigationTitle("Your club").fitQuestInlineTitle()
    }
}

struct ClubAnnouncementsSection: View {
    @Environment(SportsStore.self) private var store
    let isParent: Bool
    var preview = false
    var body: some View {
        let notices = store.announcements(for: store.selectedChild.id, viewer: store.identity(isParent: isParent))
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader(title: "From your club", subtitle: "Official-style notices • Fictional samples")
            ForEach(preview ? Array(notices.prefix(2)) : notices) { notice in
                NavigationLink {
                    AnnouncementDetailView(announcement: notice)
                } label: {
                    VStack(alignment: .leading, spacing: 10) {
                        if notice.isPinned { Label("Pinned update", systemImage: "pin.fill").font(.caption.bold()) }
                        Text(notice.title).font(FitQuestTypography.title)
                        Text(notice.content).font(.subheadline).lineLimit(3)
                        Text("\(notice.category.rawValue) • \(notice.publishedAt.formatted(date: .abbreviated, time: .omitted))")
                            .font(.caption)
                        Text(store.club.name).font(.caption)
                    }
                    .foregroundStyle(FitQuestColors.ink)
                    .modifier(CardSurface(color: notice.isPinned ? FitQuestColors.yellow.opacity(0.18) : .white))
                }.buttonStyle(SportsPressStyle())
            }
        }
    }
}
struct AnnouncementDetailView: View {
    @Environment(SportsStore.self) private var store
    let announcement: ClubAnnouncement
    var body: some View {
        PageContent {
            ProgressPill(text: "SAMPLE CLUB NOTICE", symbol: "megaphone.fill", color: FitQuestColors.sky)
            Text(announcement.title).font(FitQuestTypography.hero)
            Text(announcement.category.rawValue).font(FitQuestTypography.headline)
            Text(announcement.publishedAt, format: .dateTime.month().day().year())
            Text(announcement.content)
            if let attachment = announcement.attachmentMetadata {
                Label(attachment, systemImage: "paperclip").font(.footnote)
            }
            Text("Published by \(store.displayName(announcement.authorID)) • \(store.club.name)").font(.footnote)
            Label("Only authorized club staff can publish notices. This demo has no publishing role.", systemImage: "lock.fill")
                .font(.footnote)
        }.navigationTitle("Club notice").fitQuestInlineTitle()
    }
}
