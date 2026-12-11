# FitQuest Kids — Sleep & Hydration

## Run and demonstrate
Select MyApp and an installed iPhone simulator, then Run (Command-R).
Choose Kid after onboarding.

1. Home has five tabs: Home, Activities, Food, Sleep, Hydration.
2. Open Sleep. Tap Log your sleep. Set the sleep date/bedtime and the actual wake-up date/time; optionally select a mood. Save.
3. The latest sleep card, week chart, history, and Home sleep summary update immediately.
4. Tap a sleep history row to inspect, edit, or delete it. Deletion requires confirmation.
5. Open Hydration. Tap +100, +150, +250, or +500 ml to record a drink now.
6. Tap the bottle or Custom amount or earlier drink to enter an amount and date/time.
7. Today's total, latest drink, chart, history, and Home water summary update immediately.
8. Tap a water entry to edit/delete. All water history includes earlier dates.
9. Home's XP & Rewards button opens the original sample XP plus journal explorer badges.
10. Home's avatar opens Profile. Exit Demo returns to role selection; choose Parent to check the unchanged family dashboard.

## State and architecture
FitQuestRootView owns one @State WellnessStore, injected through SwiftUI Observation.
WellnessStore is a MainActor-isolated in-memory repository/view model shared by both trackers,
Home, and Rewards. Form drafts stay local until Save. No global singleton, network,
disk persistence, cloud dependencies, or authentication is introduced.

Core/Wellness contains Foundation models, centralized validation, formatting, repository
mutations, calendar-aware queries, and badge history. Every record has a childID.
ChildProfile now has an explicit stable ID. Models are Codable and independent of SwiftUI.
Future parent access can use child-scoped queries; these IDs are not authorization.

New views are grouped under Features/Sleep, Features/Hydration, and Features/Rewards.
WellnessHomeCards integrates the existing child Home. JournalComponents provides shared
charts, empty states, tips, errors, and session notices. The existing mascot supports
a sleeping expression without changing its default appearance.

## Data rules
- Start empty: no fabricated sleep or water values.
- Save keeps records across tab changes and demo role switching in the current session.
- Closing the app clears journals and achievements, consistent with the original demo.
- Sleep uses full absolute Dates, not clock-only subtraction. Both dates are editable.
- One sleep entry must last 1 minute–36 hours, be completed, and not overlap another
  entry for that child. Naps and records crossing multiple dates are supported.
- The range is a typo guard, not a recommended sleep duration.
- Water entries accept whole numbers 1–1,000 ml and past/current timestamps.
  This is a per-entry input guard, not an intake target. There is no daily goal.
- Weekly sleep totals group by wake-up day; naps on the same day are added.
- Water groups by the drink date. Weeks include today and the preceding six calendar days.
- Calendar boundaries use the device's current time zone; historical day grouping follows
  that zone if the device zone changes. Elapsed sleep duration stays unchanged.
- Missing chart days show a cross and “No entry” in the accessible daily-value list,
  never an invented zero. Numeric chart bars have no goal or recommendation line.
- Water bottle fill is decorative and asymptotic; it is not a target percentage or scale.
- One-time per-child badges acknowledge the first valid journal save. No journal XP,
  volume rewards, sleep-duration rewards, streaks, or rankings are awarded.
  Badge history survives corrections/deletions to prevent duplicate achievements.

## Tests
Package.swift is a dependency-free test harness over the exact Core/Wellness app sources.
It adds no package dependency to the app. Open Package.swift separately in Xcode to run
its Swift Testing suite, or use an Xcode Swift toolchain (Swift 6+ for Swift Testing):

    DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer xcrun swift test

In restricted environments, use writable cache directories:

    DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer CLANG_MODULE_CACHE_PATH=/tmp/FitQuestClangCache SWIFTPM_MODULECACHE_OVERRIDE=/tmp/FitQuestSwiftCache xcrun swift test --scratch-path /tmp/FitQuestJournalBuild --cache-path /tmp/FitQuestPackageCache --config-path /tmp/FitQuestPackageConfig --security-path /tmp/FitQuestPackageSecurity --disable-sandbox

Tests cover overnight durations, spring/fall DST, multi-date sleep, reversed/zero/too-short/
too-long/future intervals, overlaps, water parsing/range errors, CRUD and metadata,
weekly missing-data semantics, midnight/year boundaries, daily summaries, child isolation,
invalid update atomicity, and badges across edit/delete/recreate cycles.

## Accessibility checks
Text uses scalable native styles; content scrolls; quick-add tiles adapt to width.
Controls have at least 44-point targets. Decorative artwork is hidden from VoiceOver.
Chart values are available as labeled text under Read daily values.
Reduce Motion disables bubble motion and sleep entrance movement.

Manual checks: large accessibility text, VoiceOver reading order, Reduce Motion, small iPhone,
landscape, canceling both forms, validation messages, deletion cancellation, tab switching,
returning from background across midnight, and Parent mode.

## Scope
Activities and Food remain their existing previews. Parent analytics and permissions are
intentionally not implemented. Parent summary cards retain clearly labeled sample data.
The original sample XP is separate from real journal inputs. Local journaling is a demo,
not a medical assessment or prescribed wellness plan.
