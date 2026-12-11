import Foundation

enum SportsRole: String, Codable { case child, parent }

struct DemoIdentity: Equatable {
    let id: String
    let role: SportsRole
}

struct SportsChild: Identifiable, Codable, Equatable {
    let id: String
    let name: String
    let age: Int
    let clubID: String
}

enum EventType: String, Codable, CaseIterable, Identifiable {
    case training = "Training", match = "Match", tournament = "Tournament"
    case clubEvent = "Club Event", personalPractice = "Personal Practice", other = "Other"
    var id: String { rawValue }
    var symbol: String {
        switch self {
        case .training: return "figure.basketball"
        case .match: return "sportscourt"
        case .tournament: return "trophy"
        case .clubEvent: return "person.3"
        case .personalPractice: return "figure.run"
        case .other: return "calendar"
        }
    }
}

enum EventSource: String, Codable { case parentCreated, clubIssued }
enum EventStatus: String, Codable, CaseIterable { case scheduled, cancelled, rescheduled }
enum RepeatFrequency: String, Codable, CaseIterable { case never = "Never", weekly = "Weekly", weekdays = "Selected weekdays" }

struct RecurrenceRule: Codable, Equatable {
    var frequency: RepeatFrequency = .never
    var weekdays: Set<Int> = []
}

struct SportsEvent: Identifiable, Codable, Equatable {
    var id = UUID()
    var title: String
    var description: String = ""
    var eventType: EventType = .training
    var startDate: Date
    var endDate: Date
    var location: String = ""
    var childIDs: Set<String>
    var clubID: String?
    var createdBy: String
    var sourceType: EventSource = .parentCreated
    var recurrenceRule = RecurrenceRule()
    var status: EventStatus = .scheduled
    // Recurrence stays at venue-local wall time when the device travels or DST changes.
    var timeZoneID: String = TimeZone.current.identifier
}

struct EventOccurrence: Identifiable, Equatable {
    let event: SportsEvent
    let startDate: Date
    let endDate: Date
    var id: String { "\(event.id.uuidString)-\(startDate.timeIntervalSinceReferenceDate)" }
}

enum ScheduleExpansion {
    static func occurrences(of event: SportsEvent, in interval: DateInterval) -> [EventOccurrence] {
        guard interval.end > interval.start else { return [] }
        if event.recurrenceRule.frequency == .never {
            return event.startDate < interval.end && event.endDate > interval.start
                ? [EventOccurrence(event: event, startDate: event.startDate, endDate: event.endDate)] : []
        }
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: event.timeZoneID) ?? .current
        let time = calendar.dateComponents([.hour, .minute, .second], from: event.startDate)
        let duration = event.endDate.timeIntervalSince(event.startDate)
        // Look back one day to include overnight occurrences intersecting the range.
        var day = calendar.date(byAdding: .day, value: -1, to: calendar.startOfDay(for: interval.start)) ?? interval.start
        let firstDay = calendar.startOfDay(for: event.startDate)
        day = max(day, firstDay)
        var result: [EventOccurrence] = []
        while day < interval.end {
            let weekday = calendar.component(.weekday, from: day)
            let matches = event.recurrenceRule.frequency == .weekly
                ? weekday == calendar.component(.weekday, from: event.startDate)
                : event.recurrenceRule.weekdays.contains(weekday)
            if matches, let start = calendar.date(bySettingHour: time.hour ?? 0, minute: time.minute ?? 0,
                                                   second: time.second ?? 0, of: day,
                                                   matchingPolicy: .nextTime, repeatedTimePolicy: .first),
               start >= event.startDate, start < interval.end, start.addingTimeInterval(duration) > interval.start {
                result.append(EventOccurrence(event: event, startDate: start, endDate: start.addingTimeInterval(duration)))
            }
            guard let next = calendar.date(byAdding: .day, value: 1, to: day), next > day else { break }
            day = next
        }
        return result
    }
}

struct SportsClub: Identifiable, Codable {
    let id: String
    let name: String
    let description: String
    let location: String
    let trainingVenue: String
    let contactDetails: String
    let teamInformation: String
}

enum AnnouncementCategory: String, Codable, CaseIterable {
    case general = "General Announcement", training = "Training Update", tournament = "Tournament Notice"
    case match = "Match Update", clubEvent = "Club Event", important = "Important Information"
}

struct ClubAnnouncement: Identifiable, Codable {
    let id: String
    let clubID: String
    let authorID: String
    let title: String
    let content: String
    let category: AnnouncementCategory
    let publishedAt: Date
    let isPinned: Bool
    var attachmentMetadata: String? = nil
    var isChildAppropriate = true
}

enum ConversationType: String, Codable { case direct, approvedGroup, clubStaff, family }
struct Conversation: Identifiable, Codable {
    let id: String
    let title: String
    let conversationType: ConversationType
    let authorizedParticipantIDs: Set<String>
    var lastMessageAt: Date
    var isReadOnly = false
}
enum DeliveryStatus: String, Codable { case localOnly }
struct Message: Identifiable, Codable, Equatable {
    var id = UUID()
    let conversationID: String
    let senderID: String
    let content: String
    let sentAt: Date
    var deliveryStatus: DeliveryStatus = .localOnly
}
struct SafetyReport: Identifiable, Codable {
    var id = UUID()
    let messageID: UUID
    let reporterID: String
    let createdAt: Date
}

enum Sport: String, Codable, CaseIterable, Identifiable {
    case basketball = "Basketball", football = "Football", badminton = "Badminton"
    case running = "Running", cycling = "Cycling", swimming = "Swimming"
    var id: String { rawValue }
    var symbol: String {
        switch self {
        case .basketball: return "basketball.fill"
        case .football: return "soccerball"
        case .badminton: return "figure.badminton"
        case .running: return "figure.run"
        case .cycling: return "figure.outdoor.cycle"
        case .swimming: return "figure.pool.swim"
        }
    }
}
struct SportsChallenge: Identifiable {
    let id: String
    let title: String
    let sport: Sport
    let instructions: String
    let xp: Int
}
struct SkillTutorial: Identifiable {
    let id: String
    let title: String
    let difficulty: String
    let sport: Sport
    let description: String
    let instructions: [String]
    let safetyGuidance: String
    var videoURL: URL? = nil
}
struct SportsHighlight: Identifiable {
    let id: String
    let title: String
    let category: String
    let summary: String
    // Only populate after rights and age-appropriateness review.
    var authorizedVideoURL: URL? = nil
}
struct PrivateTrainingClip: Identifiable, Codable {
    let id: UUID
    let childID: String
    let title: String
    let localFilename: String
    let parentApproved: Bool
}
enum SportsError: LocalizedError, Equatable {
    case unauthorized, invalidEvent, invalidMessage, missingRecord, rateLimited, storageUnavailable
    var errorDescription: String? {
        switch self {
        case .unauthorized: return "This demo profile does not have permission for that action."
        case .invalidEvent: return "Add a title, a linked child, and an end time after the start (within 24 hours). Select at least one weekday for a repeating event."
        case .invalidMessage: return "Write a message between 1 and 2,000 characters."
        case .missingRecord: return "This record is no longer available."
        case .rateLimited: return "Please wait a moment before sending more messages."
        case .storageUnavailable: return "Local demo storage could not be read. Your existing file has been preserved. Reset the demo explicitly to start again."
        }
    }
}
