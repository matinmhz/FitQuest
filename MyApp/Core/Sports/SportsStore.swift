import Foundation
import Observation

@MainActor protocol ScheduleRepository {
    func occurrences(childID: String, viewer: DemoIdentity, in interval: DateInterval) -> [EventOccurrence]
    func saveEvent(_ event: SportsEvent, as actor: DemoIdentity) throws
    func deleteEvent(id: UUID, as actor: DemoIdentity) throws
}
@MainActor protocol ClubRepository {
    func announcements(for childID: String, viewer: DemoIdentity) -> [ClubAnnouncement]
}
@MainActor protocol MessagingRepository {
    func conversations(for actor: DemoIdentity) -> [Conversation]
    func messages(in conversationID: String, as actor: DemoIdentity) -> [Message]
    func send(_ content: String, to conversationID: String, as actor: DemoIdentity) throws
    func report(messageID: UUID, as actor: DemoIdentity) throws
}

struct SportsSnapshot: Codable {
    var version = 1
    var events: [SportsEvent]
    var conversations: [Conversation]
    var messages: [Message]
    var completedChallenges: [String: Set<String>] = [:]
    var avatars: [String: String] = [:]
    var readMessageIDs: [String: Set<UUID>] = [:]
    var reports: [SafetyReport] = []
    var notificationsEnabled = true
}

@MainActor protocol SportsPersistence {
    func load() throws -> SportsSnapshot?
    func save(_ snapshot: SportsSnapshot) throws
}
@MainActor struct FileSportsPersistence: SportsPersistence {
    let url: URL
    static var demo: FileSportsPersistence {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        return FileSportsPersistence(url: base.appendingPathComponent("FitQuestFictionalDemo/sports-v1.json"))
    }
    func load() throws -> SportsSnapshot? {
        guard FileManager.default.fileExists(atPath: url.path) else { return nil }
        let value = try JSONDecoder().decode(SportsSnapshot.self, from: Data(contentsOf: url))
        guard value.version == 1 else { throw SportsError.storageUnavailable }
        return value
    }
    func save(_ snapshot: SportsSnapshot) throws {
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        let data = try JSONEncoder().encode(snapshot)
        #if os(iOS)
        try data.write(to: url, options: [.atomic, .completeFileProtection])
        #else
        try data.write(to: url, options: .atomic)
        #endif
    }
}

/// A single local, fictional demo repository. Demo identities are NOT authentication.
/// Remote adapters must derive identity from authentication and enforce every policy server-side.
@MainActor @Observable
final class SportsStore: ScheduleRepository, ClubRepository, MessagingRepository {
    private(set) var snapshot: SportsSnapshot
    private(set) var storageError: String?
    private(set) var scheduleFeedback: String?
    var selectedChildID = "demo-alex"
    let children = SportsFixtures.children
    let club = SportsFixtures.club
    let challenges = SportsFixtures.challenges
    let tutorials = SportsFixtures.tutorials
    let highlights = SportsFixtures.highlights
    private let notices: [ClubAnnouncement]
    @ObservationIgnored private let persistence: (any SportsPersistence)?
    @ObservationIgnored private let now: () -> Date
    @ObservationIgnored private var storageBlocked = false

    convenience init() {
        self.init(persistence: FileSportsPersistence.demo)
    }

    init(persistence: (any SportsPersistence)?, now: @escaping () -> Date = Date.init) {
        self.persistence = persistence
        self.now = now
        let date = now()
        snapshot = Self.seed(date)
        notices = SportsFixtures.announcements(now: date)
        do {
            if let saved = try persistence?.load() { snapshot = saved }
            else { try persistence?.save(snapshot) }
        } catch {
            storageBlocked = true
            storageError = SportsError.storageUnavailable.localizedDescription
        }
    }
    private static func seed(_ date: Date) -> SportsSnapshot {
        SportsSnapshot(events: SportsFixtures.events(now: date), conversations: SportsFixtures.conversations(now: date),
                       messages: SportsFixtures.messages(now: date))
    }
    private func commit(_ draft: SportsSnapshot) throws {
        guard !storageBlocked else { throw SportsError.storageUnavailable }
        try persistence?.save(draft)
        snapshot = draft
    }
    func resetDemo(as actor: DemoIdentity) throws {
        guard actor == SportsFixtures.parent else { throw SportsError.unauthorized }
        let draft = Self.seed(now())
        try persistence?.save(draft)
        snapshot = draft
        storageBlocked = false
        storageError = nil
        scheduleFeedback = nil
    }
    var selectedChild: SportsChild { children.first { $0.id == selectedChildID } ?? children[0] }
    func identity(isParent: Bool) -> DemoIdentity {
        isParent ? SportsFixtures.parent : DemoIdentity(id: selectedChild.id, role: .child)
    }
    func canView(childID: String, as actor: DemoIdentity) -> Bool {
        children.contains { $0.id == childID } &&
        (actor == SportsFixtures.parent || (actor.role == .child && actor.id == childID))
    }
    func canManage(_ event: SportsEvent, as actor: DemoIdentity) -> Bool {
        actor == SportsFixtures.parent && event.createdBy == actor.id && event.sourceType == .parentCreated
        && !event.childIDs.isEmpty && event.childIDs.allSatisfy { canView(childID: $0, as: actor) }
    }
    func occurrences(childID: String, viewer: DemoIdentity, in interval: DateInterval) -> [EventOccurrence] {
        guard canView(childID: childID, as: viewer) else { return [] }
        return snapshot.events.filter { $0.childIDs.contains(childID) }
            .flatMap { ScheduleExpansion.occurrences(of: $0, in: interval) }
            .sorted { $0.startDate == $1.startDate ? $0.id < $1.id : $0.startDate < $1.startDate }
    }
    func upcoming(childID: String, viewer: DemoIdentity, from date: Date = Date()) -> [EventOccurrence] {
        let end = Calendar.current.date(byAdding: .day, value: 90, to: date) ?? date
        return occurrences(childID: childID, viewer: viewer, in: DateInterval(start: date, end: end))
            .filter { $0.event.status != .cancelled }
    }
    func saveEvent(_ event: SportsEvent, as actor: DemoIdentity) throws {
        guard canManage(event, as: actor), event.clubID == nil else { throw SportsError.unauthorized }
        if let old = snapshot.events.first(where: { $0.id == event.id }) {
            guard canManage(old, as: actor) else { throw SportsError.unauthorized }
        }
        let duration = event.endDate.timeIntervalSince(event.startDate)
        guard !event.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              event.title.count <= 120, event.description.count <= 4000,
              event.startDate.timeIntervalSinceReferenceDate.isFinite,
              duration.isFinite, duration > 0, duration <= 86400,
              TimeZone(identifier: event.timeZoneID) != nil,
              event.recurrenceRule.frequency != .weekdays ||
              (!event.recurrenceRule.weekdays.isEmpty && event.recurrenceRule.weekdays.allSatisfy { (1...7).contains($0) })
        else { throw SportsError.invalidEvent }
        var draft = snapshot
        if let i = draft.events.firstIndex(where: { $0.id == event.id }) { draft.events[i] = event }
        else { draft.events.append(event) }
        try commit(draft)
        scheduleFeedback = "Saved: \(event.title). Your linked child's calendar is up to date."
    }
    func deleteEvent(id: UUID, as actor: DemoIdentity) throws {
        guard let event = snapshot.events.first(where: { $0.id == id }) else { throw SportsError.missingRecord }
        guard canManage(event, as: actor) else { throw SportsError.unauthorized }
        var draft = snapshot
        draft.events.removeAll { $0.id == id }
        try commit(draft)
        scheduleFeedback = "Family event removed from the shared calendar."
    }
    func announcements(for childID: String, viewer: DemoIdentity) -> [ClubAnnouncement] {
        guard canView(childID: childID, as: viewer), let child = children.first(where: { $0.id == childID }) else { return [] }
        return notices.filter { $0.clubID == child.clubID && (viewer.role == .parent || $0.isChildAppropriate) }
            .sorted {
                if $0.isPinned != $1.isPinned { return $0.isPinned }
                return $0.publishedAt == $1.publishedAt ? $0.id < $1.id : $0.publishedAt > $1.publishedAt
            }
    }
    private func isMember(_ actor: DemoIdentity, of conversation: Conversation) -> Bool {
        guard conversation.authorizedParticipantIDs.contains(actor.id) else { return false }
        if actor == SportsFixtures.parent { return true }
        return actor.role == .child && children.contains { $0.id == actor.id } &&
            conversation.conversationType == .family &&
            conversation.authorizedParticipantIDs == Set([actor.id, SportsFixtures.parent.id])
    }
    func conversations(for actor: DemoIdentity) -> [Conversation] {
        snapshot.conversations.filter { isMember(actor, of: $0) }.sorted {
            $0.lastMessageAt == $1.lastMessageAt ? $0.id < $1.id : $0.lastMessageAt > $1.lastMessageAt
        }
    }
    func messages(in conversationID: String, as actor: DemoIdentity) -> [Message] {
        guard let conversation = snapshot.conversations.first(where: { $0.id == conversationID }),
              isMember(actor, of: conversation) else { return [] }
        return snapshot.messages.filter { $0.conversationID == conversationID }.sorted {
            $0.sentAt == $1.sentAt ? $0.id.uuidString < $1.id.uuidString : $0.sentAt < $1.sentAt
        }
    }
    func send(_ content: String, to conversationID: String, as actor: DemoIdentity) throws {
        guard let conversation = snapshot.conversations.first(where: { $0.id == conversationID }),
              isMember(actor, of: conversation), !conversation.isReadOnly else { throw SportsError.unauthorized }
        let clean = content.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty, clean.count <= 2000 else { throw SportsError.invalidMessage }
        let date = now()
        guard snapshot.messages.filter({ $0.senderID == actor.id && date.timeIntervalSince($0.sentAt) < 60 }).count < 20
        else { throw SportsError.rateLimited }
        var draft = snapshot
        draft.messages.append(Message(conversationID: conversationID, senderID: actor.id, content: clean, sentAt: date))
        if let index = draft.conversations.firstIndex(where: { $0.id == conversationID }) {
            draft.conversations[index].lastMessageAt = date
        }
        try commit(draft)
    }
    func unreadCount(_ conversationID: String, as actor: DemoIdentity) -> Int {
        messages(in: conversationID, as: actor).filter {
            $0.senderID != actor.id && !snapshot.readMessageIDs[actor.id, default: []].contains($0.id)
        }.count
    }
    func markRead(_ conversationID: String, as actor: DemoIdentity) throws {
        let ids = Set(messages(in: conversationID, as: actor).map(\.id))
        var draft = snapshot
        draft.readMessageIDs[actor.id, default: []].formUnion(ids)
        try commit(draft)
    }
    func report(messageID: UUID, as actor: DemoIdentity) throws {
        guard let message = snapshot.messages.first(where: { $0.id == messageID }),
              messages(in: message.conversationID, as: actor).contains(where: { $0.id == messageID })
        else { throw SportsError.unauthorized }
        var draft = snapshot
        if !draft.reports.contains(where: { $0.messageID == messageID && $0.reporterID == actor.id }) {
            draft.reports.append(SafetyReport(messageID: messageID, reporterID: actor.id, createdAt: now()))
        }
        try commit(draft)
    }
    func completed(for childID: String) -> Set<String> { snapshot.completedChallenges[childID, default: []] }
    func xp(for childID: String) -> Int {
        240 + challenges.filter { completed(for: childID).contains($0.id) }.reduce(0) { $0 + $1.xp }
    }
    func level(for childID: String) -> Int { 4 + max(0, xp(for: childID) - 240) / 160 }
    func complete(_ challengeID: String, as actor: DemoIdentity) throws {
        guard actor.role == .child, canView(childID: actor.id, as: actor),
              challenges.contains(where: { $0.id == challengeID }) else { throw SportsError.unauthorized }
        var draft = snapshot
        draft.completedChallenges[actor.id, default: []].insert(challengeID)
        try commit(draft)
    }
    static let avatarSymbols = ["basketball.fill", "soccerball", "star.fill", "bolt.fill", "figure.badminton"]
    func avatar(for childID: String) -> String { snapshot.avatars[childID] ?? "basketball.fill" }
    func setAvatar(_ symbol: String, childID: String, as actor: DemoIdentity) throws {
        guard canView(childID: childID, as: actor), Self.avatarSymbols.contains(symbol) else { throw SportsError.unauthorized }
        var draft = snapshot
        draft.avatars[childID] = symbol
        try commit(draft)
    }
    func setNotifications(_ enabled: Bool, as actor: DemoIdentity) throws {
        guard actor == SportsFixtures.parent else { throw SportsError.unauthorized }
        var draft = snapshot
        draft.notificationsEnabled = enabled
        try commit(draft)
    }
    func displayName(_ id: String) -> String {
        if id == SportsFixtures.parent.id { return "Sam" }
        if let child = children.first(where: { $0.id == id }) { return child.name }
        return ["demo-taylor": "Taylor", "demo-morgan": "Morgan", "demo-coach": "Coach Jordan"][id] ?? "Demo participant"
    }
}
