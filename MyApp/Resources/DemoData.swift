import Foundation

/// Preview fixture derived from the same catalog used by the live demo.
enum DemoData {
    static var dailyQuest: Quest {
        let challenge = SportsFixtures.challenges.first { $0.id == "daily" } ?? SportsFixtures.challenges[0]
        return Quest(id: challenge.id, title: challenge.title, subtitle: challenge.instructions,
                     symbol: challenge.sport.symbol, xp: challenge.xp)
    }
}
