import SwiftUI

struct SportsPressStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.98 : 1)
            .opacity(configuration.isPressed ? 0.85 : 1)
            .animation(reduceMotion ? nil : .easeOut(duration: 0.15), value: configuration.isPressed)
    }
}
struct SportsEmptyCard: View {
    let title: String
    let message: String
    let symbol: String
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(title, systemImage: symbol).font(FitQuestTypography.title)
            Text(message).foregroundStyle(FitQuestColors.secondaryText)
        }.modifier(CardSurface())
    }
}
struct LinkedChildPicker: View {
    @Environment(SportsStore.self) private var store
    var body: some View {
        @Bindable var store = store
        Picker("Linked child", selection: $store.selectedChildID) {
            ForEach(store.children) { Text("\($0.name), age \($0.age)").tag($0.id) }
        }
        .pickerStyle(.menu)
        .frame(minHeight: 44)
        .accessibilityHint("Updates the family dashboard and the child demo profile")
    }
}
struct SportsProgressCard: View {
    @Environment(SportsStore.self) private var store
    let childID: String
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            ProgressPill(text: "Level \(store.level(for: childID)) • Team player", symbol: "star.fill")
            Text("\(store.xp(for: childID)) XP").font(FitQuestTypography.title)
            ProgressView(value: Double((store.xp(for: childID) - 240) % 160), total: 160)
                .tint(FitQuestColors.action).accessibilityLabel("Progress toward next level")
            Text("\(store.completed(for: childID).count) completed challenges").font(.subheadline)
            if !store.completed(for: childID).isEmpty {
                Label("First Play badge earned", systemImage: "medal.fill").font(FitQuestTypography.headline)
            }
            Text("Your original 240 demo XP is retained. Every challenge earns XP once.").font(.footnote)
                .foregroundStyle(FitQuestColors.secondaryText)
        }.modifier(CardSurface())
    }
}
struct UpcomingSportsSection: View {
    @Environment(SportsStore.self) private var store
    let isParent: Bool
    @State private var selected: EventOccurrence?
    var body: some View {
        let upcoming = store.upcoming(childID: store.selectedChild.id, viewer: store.identity(isParent: isParent))
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader(title: "Today on your team")
            let today = upcoming.filter { Calendar.current.isDateInToday($0.startDate) }
            if today.isEmpty { Text("No more events today. Enjoy moving at your own pace.").font(.subheadline) }
            ForEach(today) { event in
                Button { selected = event } label: { EventRow(occurrence: event) }.buttonStyle(SportsPressStyle())
            }
            ForEach([EventType.training, .match, .tournament], id: \.self) { type in
                if let event = upcoming.first(where: { $0.event.eventType == type }) {
                    SectionHeader(title: "Next \(type.rawValue.lowercased())")
                    Button { selected = event } label: { EventRow(occurrence: event) }.buttonStyle(SportsPressStyle())
                }
            }
        }
        .sheet(item: $selected) { EventDetailView(occurrence: $0, isParent: isParent) }
    }
}
