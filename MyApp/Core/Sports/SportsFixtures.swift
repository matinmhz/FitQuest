import Foundation

enum SportsFixtures {
    static let parent = DemoIdentity(id: "demo-sam", role: .parent)
    static let children = [
        SportsChild(id: "demo-alex", name: "Alex", age: 10, clubID: "demo-club"),
        SportsChild(id: "demo-riley", name: "Riley", age: 12, clubID: "demo-club")
    ]
    static let club = SportsClub(id: "demo-club", name: "FitQuest Basketball Club",
        description: "A fictional community club where every player belongs. Build skills, support your teammates, and enjoy the game.",
        location: "Demo Sports District", trainingVenue: "Sports Hall A",
        contactDetails: "Fictional contact: coach@fitquest.example",
        teamInformation: "Junior team • Ages 8–13 • Coach Jordan (fictional)")
    static let challenges = [
        SportsChallenge(id: "dribbles", title: "Practice 20 dribbles", sport: .basketball, instructions: "Find a clear, flat space. Keep your knees soft and bounce the ball gently with your fingertips. Try 10 bounces with each hand.", xp: 30),
        SportsChallenge(id: "shooting", title: "Shooting practice", sport: .basketball, instructions: "With an adult nearby, choose a comfortable distance from a suitable hoop. Take 10 relaxed shots. Celebrate your effort, whether they go in or not.", xp: 40),
        SportsChallenge(id: "balance", title: "Balance challenge", sport: .badminton, instructions: "Stand beside a stable support on a flat surface. Balance briefly on each foot, then practice five gentle racket swings with plenty of space.", xp: 25),
        SportsChallenge(id: "passing", title: "Football passing practice", sport: .football, instructions: "With a trusted teammate, use the inside of your foot for 10 gentle passes. Keep the ball on the ground.", xp: 30),
        SportsChallenge(id: "daily", title: "Take the scenic route", sport: .running, instructions: "Explore an outdoor route with your family. Walk or jog at your own comfortable pace and look for three interesting things.", xp: 50),
        SportsChallenge(id: "cycle", title: "Ready to ride", sport: .cycling, instructions: "Ask an adult to check your bike and helmet. Practice controlled starts and stops in a safe, traffic-free space.", xp: 30),
        SportsChallenge(id: "swim", title: "Pool confidence", sport: .swimming, instructions: "With your swimming instructor or supervising adult, practice a skill they choose for your ability in a supervised pool. Never swim alone.", xp: 30)
    ]
    static let tutorials: [SkillTutorial] = [
        SkillTutorial(id: "dribbling", title: "Dribbling", difficulty: "Beginner", sport: .basketball,
            description: "Feel comfortable moving with the ball.", instructions: ["Start with soft knees and your eyes forward.", "Push the ball with your fingertips at waist height.", "Try each hand slowly before walking."], safetyGuidance: "Use a clear, flat space and shoes with grip."),
        SkillTutorial(id: "shooting", title: "Shooting", difficulty: "Beginner", sport: .basketball,
            description: "Build a relaxed shooting routine.", instructions: ["Face the basket with balanced feet.", "Place your guide hand beside the ball.", "Extend gently and follow through."], safetyGuidance: "Choose a suitable hoop and check that nobody is under it."),
        SkillTutorial(id: "layups", title: "Layups", difficulty: "Developing", sport: .basketball,
            description: "Put your steps and shot together.", instructions: ["Walk toward the basket from the side.", "Practice two controlled steps without a ball.", "Add a gentle shot with your coach's help."], safetyGuidance: "Learn slowly with a coach. Keep the landing area clear."),
        SkillTutorial(id: "passing", title: "Passing", difficulty: "Beginner", sport: .basketball,
            description: "Help your teammate receive the ball.", instructions: ["Make eye contact with your teammate.", "Step forward and pass gently from your chest.", "Aim at their hands, away from their face."], safetyGuidance: "Agree before passing and leave space between players."),
        SkillTutorial(id: "defense", title: "Defense", difficulty: "Developing", sport: .basketball,
            description: "Move your feet and respect other players.", instructions: ["Bend your knees comfortably.", "Slide sideways with short steps.", "Keep a safe distance and avoid contact."], safetyGuidance: "Practice without contact. Stop if anything hurts.")
    ]
    static let highlights = [
        SportsHighlight(id: "pro", title: "What makes a great assist?", category: "Professional sport • Local sample",
            summary: "Watch for teamwork: a player notices a teammate in space and makes a well-timed pass. This is an original text example; no NBA or football footage is licensed or streamed."),
        SportsHighlight(id: "club", title: "Our teamwork moment", category: "Local club • Fictional sample",
            summary: "The junior team practiced passing to every player before shooting. Everyone helped create the chance."),
        SportsHighlight(id: "amateur", title: "A finish worth celebrating", category: "Amateur sport • Fictional sample",
            summary: "Two teammates encouraged each other all the way to the finish. Effort and kindness are highlights too.")
    ]
    static func events(now: Date, calendar: Calendar = .current) -> [SportsEvent] {
        func start(_ days: Int, _ hour: Int) -> Date {
            let day = calendar.date(byAdding: .day, value: days, to: now) ?? now
            return calendar.date(bySettingHour: hour, minute: 0, second: 0, of: day) ?? day
        }
        return [
            SportsEvent(title: "Basketball Training", description: "Bring your basketball shoes. Sample club schedule.", startDate: start(0, 17), endDate: start(0, 18), location: "Sports Hall A", childIDs: ["demo-alex", "demo-riley"], clubID: club.id, createdBy: "demo-coach", sourceType: .clubIssued, recurrenceRule: RecurrenceRule(frequency: .weekly)),
            SportsEvent(title: "Weekend Tournament", description: "A friendly junior tournament. Registration details are in Club.", eventType: .tournament, startDate: start(3, 10), endDate: start(3, 14), location: "Community Arena", childIDs: ["demo-alex", "demo-riley"], clubID: club.id, createdBy: "demo-coach", sourceType: .clubIssued),
            SportsEvent(title: "Shooting Practice", description: "A family practice session.", eventType: .personalPractice, startDate: start(1, 16), endDate: start(1, 17), location: "Neighborhood Court", childIDs: ["demo-alex"], createdBy: parent.id),
            SportsEvent(title: "Friendly Match", description: "Cheer on your teammates!", eventType: .match, startDate: start(5, 11), endDate: start(5, 12), location: "Sports Hall A", childIDs: ["demo-alex", "demo-riley"], clubID: club.id, createdBy: "demo-coach", sourceType: .clubIssued)
        ]
    }
    static func announcements(now: Date) -> [ClubAnnouncement] {
        [
            ClubAnnouncement(id: "venue", clubID: club.id, authorID: "demo-coach", title: "Training venue updated", content: "Our sample training sessions now take place in Sports Hall A. Please use the main entrance and arrive a little early to meet your coach.", category: .training, publishedAt: now, isPinned: true),
            ClubAnnouncement(id: "tournament", clubID: club.id, authorID: "demo-coach", title: "Upcoming tournament registration", content: "Families are invited to our fictional weekend tournament at Community Arena. Ask your parent to check the schedule and speak with the coach about registration. No real registration is collected in this demo.", category: .tournament, publishedAt: now.addingTimeInterval(-3600), isPinned: false, attachmentMetadata: "Tournament guide • Sample PDF metadata only"),
            ClubAnnouncement(id: "practice", clubID: club.id, authorID: "demo-coach", title: "New practice schedule", content: "Weekly basketball training includes passing, dribbling, and team games. Find the shared club-issued sessions in Schedule. Personal family plans are labeled separately.", category: .general, publishedAt: now.addingTimeInterval(-86400), isPinned: false)
        ]
    }
    static func conversations(now: Date) -> [Conversation] {
        [
            Conversation(id: "family-alex", title: "Sam & Alex", conversationType: .family, authorizedParticipantIDs: [parent.id, "demo-alex"], lastMessageAt: now),
            Conversation(id: "family-riley", title: "Sam & Riley", conversationType: .family, authorizedParticipantIDs: [parent.id, "demo-riley"], lastMessageAt: now),
            Conversation(id: "parents", title: "Sam & Taylor", conversationType: .direct, authorizedParticipantIDs: [parent.id, "demo-taylor"], lastMessageAt: now),
            Conversation(id: "team-parents", title: "Junior team parents", conversationType: .approvedGroup, authorizedParticipantIDs: [parent.id, "demo-taylor", "demo-morgan"], lastMessageAt: now),
            Conversation(id: "coach", title: "Coach Jordan • Information", conversationType: .clubStaff, authorizedParticipantIDs: [parent.id, "demo-coach"], lastMessageAt: now, isReadOnly: true)
        ]
    }
    static func messages(now: Date) -> [Message] {
        [
            Message(conversationID: "family-alex", senderID: parent.id, content: "Ready for training? I'll meet you at the court.", sentAt: now),
            Message(conversationID: "family-riley", senderID: "demo-riley", content: "Looking forward to practice!", sentAt: now),
            Message(conversationID: "parents", senderID: "demo-taylor", content: "See you at the friendly match! This is a fictional sample conversation.", sentAt: now),
            Message(conversationID: "team-parents", senderID: "demo-morgan", content: "Welcome to our parent-approved demo group.", sentAt: now),
            Message(conversationID: "coach", senderID: "demo-coach", content: "Training is in Sports Hall A. This sample information thread is read-only; authenticated coach accounts are not connected.", sentAt: now)
        ]
    }
}
