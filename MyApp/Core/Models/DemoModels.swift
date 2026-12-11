import Foundation

/// Reusable quest card model; progression is owned by SportsStore.
struct Quest: Identifiable {
    let id: String
    let title: String
    let subtitle: String
    let symbol: String
    let xp: Int
}
