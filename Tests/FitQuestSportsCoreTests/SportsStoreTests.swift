import Foundation
import Testing
@testable import FitQuestSportsCore

@MainActor
struct SportsStoreTests {
    let parent = SportsFixtures.parent
    let alex = DemoIdentity(id: "demo-alex", role: .child)
    let riley = DemoIdentity(id: "demo-riley", role: .child)

    func date(_ value: String) throws -> Date {
        try #require(ISO8601DateFormatter().date(from: value))
    }
    func event() throws -> SportsEvent {
        SportsEvent(title: "Family basketball", startDate: try date("2026-12-31T17:00:00Z"),
                    endDate: try date("2026-12-31T18:00:00Z"), childIDs: [alex.id], createdBy: parent.id,
                    timeZoneID: "Europe/Zurich")
    }
    func interval() throws -> DateInterval {
        DateInterval(start: try date("2026-12-31T00:00:00Z"), end: try date("2027-01-02T00:00:00Z"))
    }

    @Test func parentCreateEditDeletePropagatesToChild() throws {
        let store = SportsStore(persistence: nil)
        var value = try event()
        try store.saveEvent(value, as: parent)
        #expect(store.occurrences(childID: alex.id, viewer: alex, in: try interval()).contains { $0.event.id == value.id })
        value.startDate = value.startDate.addingTimeInterval(1800)
        value.status = .rescheduled
        try store.saveEvent(value, as: parent)
        let visible = try #require(store.occurrences(childID: alex.id, viewer: alex, in: interval()).first { $0.event.id == value.id })
        #expect(visible.startDate == value.startDate)
        #expect(visible.event.status == .rescheduled)
        #expect(store.snapshot.events.filter { $0.id == value.id }.count == 1)
        try store.deleteEvent(id: value.id, as: parent)
        #expect(!store.occurrences(childID: alex.id, viewer: alex, in: try interval()).contains { $0.event.id == value.id })
    }

    @Test func childAndUnrelatedParentCannotMutate() throws {
        let store = SportsStore(persistence: nil)
        let value = try event()
        for actor in [alex, DemoIdentity(id: "stranger", role: .parent), DemoIdentity(id: parent.id, role: .child)] {
            #expect(throws: SportsError.unauthorized) { try store.saveEvent(value, as: actor) }
        }
        try store.saveEvent(value, as: parent)
        #expect(throws: SportsError.unauthorized) { try store.deleteEvent(id: value.id, as: alex) }
        #expect(store.snapshot.events.contains { $0.id == value.id })
    }

    @Test func officialEventsCannotBeForgedOrEdited() throws {
        let store = SportsStore(persistence: nil)
        var official = try #require(store.snapshot.events.first { $0.sourceType == .clubIssued })
        #expect(throws: SportsError.unauthorized) { try store.deleteEvent(id: official.id, as: parent) }
        official.createdBy = parent.id
        official.sourceType = .parentCreated
        official.clubID = nil
        #expect(throws: SportsError.unauthorized) { try store.saveEvent(official, as: parent) }
        var forged = try event()
        forged.sourceType = .clubIssued
        #expect(throws: SportsError.unauthorized) { try store.saveEvent(forged, as: parent) }
        forged.sourceType = .parentCreated
        forged.childIDs = ["unknown-child"]
        #expect(throws: SportsError.unauthorized) { try store.saveEvent(forged, as: parent) }
    }

    @Test func childVisibilityIsScoped() throws {
        let store = SportsStore(persistence: nil)
        let value = try event()
        try store.saveEvent(value, as: parent)
        #expect(store.occurrences(childID: alex.id, viewer: riley, in: try interval()).isEmpty)
        #expect(!store.occurrences(childID: riley.id, viewer: riley, in: try interval()).contains { $0.event.id == value.id })
        #expect(store.occurrences(childID: alex.id, viewer: parent, in: try interval()).contains { $0.event.id == value.id })
    }

    @Test func invalidEditsAreAtomic() throws {
        let store = SportsStore(persistence: nil)
        var value = try event()
        try store.saveEvent(value, as: parent)
        let before = store.snapshot.events
        value.endDate = value.startDate
        #expect(throws: SportsError.invalidEvent) { try store.saveEvent(value, as: parent) }
        #expect(store.snapshot.events == before)
        value = try event()
        value.title = "  "
        #expect(throws: SportsError.invalidEvent) { try store.saveEvent(value, as: parent) }
        value = try event()
        value.recurrenceRule = RecurrenceRule(frequency: .weekdays)
        #expect(throws: SportsError.invalidEvent) { try store.saveEvent(value, as: parent) }
    }

    @Test func weeklyRecurrenceAcrossSpringDST() throws {
        var value = try event()
        value.startDate = try date("2026-03-22T16:00:00Z") // 17:00 Zurich
        value.endDate = value.startDate.addingTimeInterval(3600)
        value.recurrenceRule.frequency = .weekly
        let results = ScheduleExpansion.occurrences(of: value, in: DateInterval(
            start: try date("2026-03-22T00:00:00Z"), end: try date("2026-04-06T00:00:00Z")))
        #expect(results.map(\.startDate) == [
            try date("2026-03-22T16:00:00Z"), try date("2026-03-29T15:00:00Z"), try date("2026-04-05T15:00:00Z")
        ])
    }

    @Test func weeklyRecurrenceAcrossAutumnDST() throws {
        var value = try event()
        value.startDate = try date("2026-10-18T15:00:00Z")
        value.endDate = value.startDate.addingTimeInterval(3600)
        value.recurrenceRule.frequency = .weekly
        let results = ScheduleExpansion.occurrences(of: value, in: DateInterval(
            start: try date("2026-10-18T00:00:00Z"), end: try date("2026-10-26T00:00:00Z")))
        #expect(results.map(\.startDate) == [try date("2026-10-18T15:00:00Z"), try date("2026-10-25T16:00:00Z")])
    }

    @Test func selectedWeekdaysAndYearBoundary() throws {
        var value = try event()
        value.timeZoneID = "UTC"
        value.recurrenceRule = RecurrenceRule(frequency: .weekdays, weekdays: [5, 6]) // Thu/Fri
        let results = ScheduleExpansion.occurrences(of: value, in: try interval())
        #expect(results.count == 2)
        #expect(results.last?.startDate == (try date("2027-01-01T17:00:00Z")))
    }

    @Test func overnightAndExclusiveRangeEnd() throws {
        var value = try event()
        value.startDate = try date("2026-12-31T23:30:00Z")
        value.endDate = try date("2027-01-01T00:30:00Z")
        let range = DateInterval(start: try date("2027-01-01T00:00:00Z"), end: try date("2027-01-02T00:00:00Z"))
        #expect(ScheduleExpansion.occurrences(of: value, in: range).count == 1)
        value.startDate = range.end
        value.endDate = range.end.addingTimeInterval(3600)
        #expect(ScheduleExpansion.occurrences(of: value, in: range).isEmpty)
    }

    @Test func recurrenceNeverAppearsBeforeSeriesStart() throws {
        var value = try event()
        value.recurrenceRule = RecurrenceRule(frequency: .weekdays, weekdays: Set(1...7))
        let range = DateInterval(start: value.startDate.addingTimeInterval(-86400 * 30), end: value.startDate)
        #expect(ScheduleExpansion.occurrences(of: value, in: range).isEmpty)
    }

    @Test func seriesEditCancelAndDelete() throws {
        let store = SportsStore(persistence: nil)
        var value = try event()
        value.recurrenceRule.frequency = .weekly
        try store.saveEvent(value, as: parent)
        value.startDate = value.startDate.addingTimeInterval(1800)
        value.endDate = value.endDate.addingTimeInterval(1800)
        try store.saveEvent(value, as: parent)
        let range = DateInterval(start: value.startDate, duration: 28 * 86400)
        #expect(store.occurrences(childID: alex.id, viewer: alex, in: range).filter { $0.event.id == value.id }.count == 4)
        value.status = .cancelled
        try store.saveEvent(value, as: parent)
        #expect(!store.upcoming(childID: alex.id, viewer: alex, from: value.startDate).contains { $0.event.id == value.id })
        #expect(store.occurrences(childID: alex.id, viewer: alex, in: range).contains { $0.event.id == value.id && $0.event.status == .cancelled })
        try store.deleteEvent(id: value.id, as: parent)
        #expect(!store.occurrences(childID: alex.id, viewer: alex, in: range).contains { $0.event.id == value.id })
    }

    @Test func noticesPinnedThenNewestAndScoped() {
        let store = SportsStore(persistence: nil)
        let notices = store.announcements(for: alex.id, viewer: alex)
        #expect(notices.map(\.id) == ["venue", "tournament", "practice"])
        #expect(store.announcements(for: alex.id, viewer: riley).isEmpty)
        #expect(notices.allSatisfy { $0.isChildAppropriate })
    }

    @Test func messagingMembershipAndUnknownIDs() {
        let store = SportsStore(persistence: nil)
        #expect(store.conversations(for: alex).map(\.id) == ["family-alex"])
        #expect(store.messages(in: "parents", as: alex).isEmpty)
        for id in ["parents", "coach", "unknown", "family-riley", "team-parents"] {
            #expect(throws: SportsError.unauthorized) { try store.send("Hello", to: id, as: alex) }
        }
        #expect(throws: SportsError.unauthorized) { try store.send("Hello", to: "coach", as: parent) }
        #expect(throws: SportsError.unauthorized) {
            try store.send("Hello", to: "parents", as: DemoIdentity(id: "demo-taylor", role: .parent))
        }
    }

    @Test func sendReceiveOrderingAndUnreadAcrossRoles() throws {
        var now = try date("2026-12-11T12:00:00Z")
        let store = SportsStore(persistence: nil, now: { now })
        try store.markRead("family-alex", as: alex)
        #expect(store.unreadCount("family-alex", as: alex) == 0)
        now = now.addingTimeInterval(1)
        try store.send(" See you at training! ", to: "family-alex", as: parent)
        now = now.addingTimeInterval(1)
        try store.send("Thanks!", to: "family-alex", as: alex)
        let messages = store.messages(in: "family-alex", as: alex)
        #expect(messages.suffix(2).map(\.content) == ["See you at training!", "Thanks!"])
        #expect(messages.map(\.sentAt) == messages.map(\.sentAt).sorted())
        #expect(store.unreadCount("family-alex", as: alex) == 1)
        #expect(store.unreadCount("family-alex", as: parent) == 1)
        try store.markRead("family-alex", as: parent)
        #expect(store.unreadCount("family-alex", as: parent) == 0)
    }

    @Test func messageValidationAndRateLimit() throws {
        let store = SportsStore(persistence: nil)
        for content in [" \n ", String(repeating: "x", count: 2001)] {
            #expect(throws: SportsError.invalidMessage) { try store.send(content, to: "family-alex", as: alex) }
        }
        for _ in 0..<20 { try store.send("Practice!", to: "family-alex", as: alex) }
        #expect(throws: SportsError.rateLimited) { try store.send("Again", to: "family-alex", as: alex) }
    }

    @Test func sportsXPIsIdempotentAndIsolated() throws {
        let store = SportsStore(persistence: nil)
        #expect(store.xp(for: alex.id) == 240)
        try store.complete("dribbles", as: alex)
        try store.complete("dribbles", as: alex)
        #expect(store.xp(for: alex.id) == 270)
        #expect(store.completed(for: alex.id).count == 1)
        #expect(store.xp(for: riley.id) == 240)
        #expect(throws: SportsError.unauthorized) { try store.complete("dribbles", as: parent) }
        #expect(throws: SportsError.unauthorized) { try store.complete("invented", as: alex) }
    }

    @Test func reportMembershipAndDeduplication() throws {
        let store = SportsStore(persistence: nil)
        let message = try #require(store.messages(in: "family-alex", as: alex).first)
        try store.report(messageID: message.id, as: alex)
        try store.report(messageID: message.id, as: alex)
        #expect(store.snapshot.reports.count == 1)
        #expect(throws: SportsError.unauthorized) { try store.report(messageID: message.id, as: riley) }
    }

    @Test func persistenceRoundTripAndResetIsolation() throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: directory) }
        let persistence = FileSportsPersistence(url: directory.appendingPathComponent("sports-v1.json"))
        let store = SportsStore(persistence: persistence)
        let value = try event()
        try store.saveEvent(value, as: parent)
        try store.send("Saved locally", to: "family-alex", as: alex)
        try store.complete("dribbles", as: alex)
        try store.setAvatar("star.fill", childID: alex.id, as: alex)
        try store.setNotifications(false, as: parent)
        let restored = SportsStore(persistence: persistence)
        #expect(restored.snapshot.events.contains(value))
        #expect(restored.messages(in: "family-alex", as: parent).contains { $0.content == "Saved locally" })
        #expect(restored.xp(for: alex.id) == 270)
        #expect(restored.avatar(for: alex.id) == "star.fill")
        #expect(!restored.snapshot.notificationsEnabled)
        let unrelated = directory.appendingPathComponent("legacy-records.json")
        try Data("preserve me".utf8).write(to: unrelated)
        #expect(throws: SportsError.unauthorized) { try restored.resetDemo(as: alex) }
        try restored.resetDemo(as: parent)
        #expect(!restored.snapshot.events.contains(value))
        #expect(restored.xp(for: alex.id) == 240)
        #expect(try String(contentsOf: unrelated, encoding: .utf8) == "preserve me")
    }

    @Test func corruptPersistenceIsPreservedUntilExplicitReset() throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: directory) }
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let url = directory.appendingPathComponent("sports-v1.json")
        let original = Data("invalid existing records".utf8)
        try original.write(to: url)
        let store = SportsStore(persistence: FileSportsPersistence(url: url))
        #expect(store.storageError != nil)
        #expect(throws: SportsError.storageUnavailable) { try store.saveEvent(event(), as: parent) }
        #expect(try Data(contentsOf: url) == original)
        try store.resetDemo(as: parent)
        #expect(store.storageError == nil)
        #expect(try FileSportsPersistence(url: url).load() != nil)
    }

    @Test func failedWriteDoesNotUpdateUIState() throws {
        let persistence = FailingPersistence()
        let store = SportsStore(persistence: persistence)
        persistence.failWrites = true
        let before = store.snapshot.events
        #expect(throws: CocoaError.self) { try store.saveEvent(event(), as: parent) }
        #expect(store.snapshot.events == before)
        #expect(throws: CocoaError.self) { try store.complete("dribbles", as: alex) }
        #expect(store.xp(for: alex.id) == 240)
    }
}

@MainActor private final class FailingPersistence: SportsPersistence {
    var failWrites = false
    func load() throws -> SportsSnapshot? { nil }
    func save(_ snapshot: SportsSnapshot) throws {
        if failWrites { throw CocoaError(.fileWriteNoPermission) }
    }
}
