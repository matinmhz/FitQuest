import SwiftUI

extension EventType {
    var color: Color {
        switch self {
        case .training: return FitQuestColors.purple
        case .match: return FitQuestColors.sky
        case .tournament: return FitQuestColors.yellow
        case .clubEvent: return FitQuestColors.mint
        case .personalPractice: return FitQuestColors.coral
        case .other: return FitQuestColors.purple.opacity(0.5)
        }
    }
}

struct ScheduleView: View {
    @Environment(SportsStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let isParent: Bool
    @State private var selectedDate = Date()
    @State private var scope = "Month"
    @State private var adding = false
    @State private var selected: EventOccurrence?
    private let calendar = Calendar.current
    private var interval: DateInterval {
        calendar.dateInterval(of: scope == "Month" ? .month : scope == "Week" ? .weekOfYear : .day, for: selectedDate)
            ?? DateInterval(start: selectedDate, duration: 86400)
    }
    private var events: [EventOccurrence] {
        store.occurrences(childID: store.selectedChild.id, viewer: store.identity(isParent: isParent), in: interval)
    }
    var body: some View {
        PageContent {
            if isParent {
                LinkedChildPicker()
                if let feedback = store.scheduleFeedback {
                    Label(feedback, systemImage: "checkmark.circle.fill").font(.callout)
                        .foregroundStyle(FitQuestColors.action)
                }
            }
            SectionHeader(title: "Make time to play", subtitle: "\(store.selectedChild.name)'s sports calendar")
            Picker("Calendar view", selection: $scope) {
                ForEach(["Day", "Week", "Month"], id: \.self) { Text($0).tag($0) }
            }.pickerStyle(.segmented)
            if scope == "Month" {
                MonthCalendar(selectedDate: $selectedDate, eventDates: events.map(\.startDate))
            } else {
                DatePicker("Choose a day", selection: $selectedDate, displayedComponents: .date)
            }
            SectionHeader(title: scope == "Week" ? "This week" : selectedDate.formatted(.dateTime.weekday().month().day()))
            let shown = scope == "Week" ? events : events.filter {
                $0.startDate < (calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: selectedDate)) ?? selectedDate)
                && $0.endDate > calendar.startOfDay(for: selectedDate)
            }
            if shown.isEmpty {
                SportsEmptyCard(title: "Room to play", message: "No events planned for this date.", symbol: "calendar")
            }
            ForEach(shown) { occurrence in
                Button { selected = occurrence } label: { EventRow(occurrence: occurrence) }.buttonStyle(SportsPressStyle())
            }
            SectionHeader(title: "Coming up", subtitle: "Next 90 days")
            let upcoming = Array(store.upcoming(childID: store.selectedChild.id, viewer: store.identity(isParent: isParent)).prefix(8))
            ForEach(upcoming) { occurrence in
                Button { selected = occurrence } label: { EventRow(occurrence: occurrence) }.buttonStyle(SportsPressStyle())
            }
            if upcoming.isEmpty { Text("No upcoming sports events.") }
            DemoNotice()
        }
        .navigationTitle("Schedule").fitQuestInlineTitle()
        .toolbar {
            if isParent { Button("Add Event", systemImage: "plus") { adding = true } }
        }
        .sheet(isPresented: $adding) { EventEditorView(childID: store.selectedChild.id, initialDate: selectedDate) }
        .sheet(item: $selected) { EventDetailView(occurrence: $0, isParent: isParent) }
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.2), value: scope)
    }
}

struct MonthCalendar: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Binding var selectedDate: Date
    let eventDates: [Date]
    private let calendar = Calendar.current
    private var days: [Date] {
        guard let range = calendar.range(of: .day, in: .month, for: selectedDate),
              let start = calendar.dateInterval(of: .month, for: selectedDate)?.start else { return [] }
        return range.compactMap { calendar.date(byAdding: .day, value: $0 - 1, to: start) }
    }
    private var leading: Int {
        guard let first = days.first else { return 0 }
        return (calendar.component(.weekday, from: first) - calendar.firstWeekday + 7) % 7
    }
    var body: some View {
        VStack(spacing: 14) {
            HStack {
                Button { move(-1) } label: { Image(systemName: "chevron.left").frame(width: 44, height: 44) }
                    .accessibilityLabel("Previous month")
                Spacer()
                Text(selectedDate, format: .dateTime.month(.wide).year()).font(FitQuestTypography.headline)
                Spacer()
                Button { move(1) } label: { Image(systemName: "chevron.right").frame(width: 44, height: 44) }
                    .accessibilityLabel("Next month")
            }
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 0), count: 7), spacing: 5) {
                ForEach(0..<7, id: \.self) { index in
                    Text(calendar.veryShortStandaloneWeekdaySymbols[(calendar.firstWeekday - 1 + index) % 7])
                        .font(.caption).accessibilityHidden(true)
                }
                ForEach(0..<leading, id: \.self) { _ in Color.clear.frame(height: 44).accessibilityHidden(true) }
                ForEach(days, id: \.self) { day in
                    let isSelected = calendar.isDate(day, inSameDayAs: selectedDate)
                    let hasEvent = eventDates.contains { calendar.isDate($0, inSameDayAs: day) }
                    Button { selectedDate = day } label: {
                        VStack(spacing: 2) {
                            Text(day, format: .dateTime.day()).font(.body)
                            Circle().fill(hasEvent ? (isSelected ? Color.white : FitQuestColors.action) : .clear).frame(width: 5, height: 5)
                        }
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .foregroundStyle(isSelected ? .white : FitQuestColors.ink)
                        .background(isSelected ? FitQuestColors.action : .clear, in: RoundedRectangle(cornerRadius: 12))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(day.formatted(date: .complete, time: .omitted))
                    .accessibilityValue("\(isSelected ? "Selected. " : "")\(hasEvent ? "Has sports events" : "No events")")
                }
            }
            Button("Today") { selectedDate = Date() }.frame(minHeight: 44)
        }
        .padding(12)
        .background(.white, in: RoundedRectangle(cornerRadius: 24))
    }
    private func move(_ value: Int) {
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.2)) {
            selectedDate = calendar.date(byAdding: .month, value: value, to: selectedDate) ?? selectedDate
        }
    }
}

struct EventRow: View {
    let occurrence: EventOccurrence
    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: occurrence.event.eventType.symbol)
                .font(.title2).frame(width: 48, height: 48)
                .background(occurrence.event.eventType.color.opacity(0.25), in: RoundedRectangle(cornerRadius: 14))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 7) {
                Text(occurrence.event.title).font(FitQuestTypography.headline)
                Text(occurrence.startDate, format: .dateTime.weekday(.abbreviated).month().day().hour().minute())
                Label(occurrence.event.location.isEmpty ? "Location to be confirmed" : occurrence.event.location, systemImage: "mappin")
                Text("\(occurrence.event.eventType.rawValue) • \(occurrence.event.sourceType == .clubIssued ? "Sample club schedule" : "Family plan")")
                    .font(.caption)
                if occurrence.event.status != .scheduled {
                    Label(occurrence.event.status.rawValue.capitalized, systemImage: "exclamationmark.circle").font(.headline)
                }
            }
        }
        .font(.subheadline)
        .foregroundStyle(FitQuestColors.ink)
        .modifier(CardSurface())
        .accessibilityElement(children: .combine)
    }
}

struct EventDetailView: View {
    @Environment(SportsStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let occurrence: EventOccurrence
    let isParent: Bool
    @State private var editing = false
    @State private var deleting = false
    @State private var errorMessage: String?
    private var current: SportsEvent? { store.snapshot.events.first { $0.id == occurrence.event.id } }
    var body: some View {
        NavigationStack {
            PageContent {
                if let event = current {
                    EventRow(occurrence: EventOccurrence(event: event,
                        startDate: event == occurrence.event ? occurrence.startDate : event.startDate,
                        endDate: event == occurrence.event ? occurrence.endDate : event.endDate))
                    Text("Ends: \((event == occurrence.event ? occurrence.endDate : event.endDate).formatted(date: .abbreviated, time: .shortened))")
                    Text(event.description.isEmpty ? "No additional details." : event.description)
                    Text("Event time zone: \(event.timeZoneID). Displayed in your device's time zone.").font(.footnote)
                    Text("Players: \(store.children.filter { event.childIDs.contains($0.id) }.map(\.name).joined(separator: ", "))")
                    if event.recurrenceRule.frequency != .never {
                        Label("Repeats: \(event.recurrenceRule.frequency.rawValue). Changes apply to the entire series, including earlier occurrences.", systemImage: "repeat")
                    }
                    if isParent && store.canManage(event, as: SportsFixtures.parent) {
                        PrimaryButton(title: "Edit family event", symbol: "pencil") { editing = true }
                        Button("Delete event or entire series", role: .destructive) { deleting = true }.frame(minHeight: 44)
                    } else {
                        Label("Read-only \(event.sourceType == .clubIssued ? "club schedule" : "family plan")", systemImage: "lock")
                    }
                    if let errorMessage { Text(errorMessage).foregroundStyle(FitQuestColors.action) }
                } else { Text("This event has been removed.") }
            }
            .navigationTitle("Event details").fitQuestInlineTitle()
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } } }
            .sheet(isPresented: $editing) {
                if let event = current { EventEditorView(childID: store.selectedChild.id, event: event) }
            }
            .confirmationDialog("Delete this event and every repeating occurrence?", isPresented: $deleting, titleVisibility: .visible) {
                Button("Delete", role: .destructive) {
                    do { try store.deleteEvent(id: occurrence.event.id, as: SportsFixtures.parent); dismiss() }
                    catch { errorMessage = error.localizedDescription }
                }
            }
        }
    }
}

struct EventEditorView: View {
    @Environment(SportsStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var draft: SportsEvent
    @State private var errorMessage: String?
    let isEditing: Bool
    init(childID: String, event: SportsEvent? = nil, type: EventType = .training, initialDate: Date = Date()) {
        isEditing = event != nil
        _draft = State(initialValue: event ?? SportsEvent(title: "", eventType: type,
            startDate: initialDate, endDate: initialDate.addingTimeInterval(3600),
            childIDs: [childID], createdBy: SportsFixtures.parent.id))
    }
    var body: some View {
        NavigationStack {
            Form {
                Section("Family sports event") {
                    TextField("Title", text: $draft.title)
                    Picker("Type", selection: $draft.eventType) {
                        ForEach(EventType.allCases) { Text($0.rawValue).tag($0) }
                    }
                    TextField("Location", text: $draft.location)
                    TextField("Description", text: $draft.description, axis: .vertical).lineLimit(3...6)
                }
                Section("Linked children") {
                    ForEach(store.children) { child in
                        Toggle(child.name, isOn: Binding(get: { draft.childIDs.contains(child.id) }, set: { selected in
                            if selected { draft.childIDs.insert(child.id) } else { draft.childIDs.remove(child.id) }
                        }))
                    }
                }
                Section("Date and time") {
                    DatePicker("Starts", selection: $draft.startDate)
                    DatePicker("Ends", selection: $draft.endDate)
                    Text("Times use \(draft.timeZoneID). Repeating sessions keep this local clock time.").font(.footnote)
                }.environment(\.timeZone, TimeZone(identifier: draft.timeZoneID) ?? .current)
                Section("Repeat") {
                    Picker("Repeats", selection: $draft.recurrenceRule.frequency) {
                        ForEach(RepeatFrequency.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                    }
                    if draft.recurrenceRule.frequency == .weekdays {
                        ForEach(1...7, id: \.self) { day in
                            Toggle(Calendar.current.weekdaySymbols[day - 1], isOn: Binding(
                                get: { draft.recurrenceRule.weekdays.contains(day) },
                                set: { if $0 { draft.recurrenceRule.weekdays.insert(day) } else { draft.recurrenceRule.weekdays.remove(day) } }))
                        }
                    }
                    Text("Edits, cancellation, and deletion apply to the whole series. Individual occurrence editing is not supported.").font(.footnote)
                }
                Section("Status") {
                    Picker("Event status", selection: $draft.status) {
                        ForEach(EventStatus.allCases, id: \.self) { Text($0.rawValue.capitalized).tag($0) }
                    }
                    Text("For a rescheduled event, update the start and end dates too. This is a family plan, not an official club notice.").font(.footnote)
                }
                if let errorMessage { Section { Text(errorMessage).foregroundStyle(FitQuestColors.action) } }
            }
            .navigationTitle(isEditing ? "Edit event" : "Add event").fitQuestInlineTitle()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        do { try store.saveEvent(draft, as: SportsFixtures.parent); dismiss() }
                        catch { errorMessage = error.localizedDescription }
                    }
                }
            }
        }
    }
}
