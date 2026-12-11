# FitQuest Kids — Sports & Club Connectivity

## Product and architecture

The existing app entry point, role selection, mascot artwork, brand palette, scalable typography,
rounded card surfaces, and reusable controls remain. Child tabs are Home, Sports, Schedule, Club,
and Messages. Parent tabs are Home, Schedule, Club, Messages, and Profile.

FitQuestRootView owns one observable SportsStore for both roles. Foundation models, calendar
expansion, permission checks, fixtures, and persistence live in Core/Sports. ScheduleRepository,
ClubRepository, and MessagingRepository define replacement boundaries for a future backend.
UI forms keep drafts until Save; persistence succeeds before observable state changes.

The inspected baseline had no backend, authentication, disk persistence, completed sports quest
history, or Avatar Studio. Its original 240 XP / level 4 is retained as the sports starting value.
New challenge completions are idempotent, child-scoped, and persistent. A level is earned for each
160 additional XP. The avatar studio now persists a selected sports symbol per linked child.

## Demo versus production

Everything is fictional and device-local. Alex (10), Riley (12), Sam, other parents, Coach Jordan,
and FitQuest Basketball Club are samples. Choosing a role is not authentication.
The parent-selected child is used when entering Child Mode; selecting Riley in Parent Profile/Home
demonstrates multiple linked children without exposing other children's calendars inside Child Mode.

Editable events, messages, read state, reports, challenge progress, avatar choices, and the local
club-update preference use Application Support/FitQuestFictionalDemo/sports-v1.json.
On iOS, atomic writes use complete file protection. This is a fictional demo store, not a suitable
repository for real children's sensitive information. It is separate from any future real account.
No service credentials, external SDK, network requests, push delivery, or realtime connection exist.

The only incoming messages are seeded examples or messages sent by switching linked family roles
on this device. Other fictional participants cannot receive or answer messages.
Coach information is read-only until authenticated staff accounts exist. Parent-to-parent and
approved-group threads permit local sends, explicitly marked local-only. There is no discovery,
arbitrary-recipient composer, public chat, or unsupervised player-to-player messaging.

Reports are membership-checked and recorded locally; the interface explains that no moderation
service receives them. Message length limits and a basic local rate limit are implemented.
These are architectural foundations, not claims of production moderation or security.

## Schedule behavior

Parent-created family events can be created, edited, cancelled, rescheduled, or deleted by Sam
only for the linked demo children. Official sample club events are read-only. Stored source,
creator, membership, and child scope are checked in the repository, not just by hiding buttons.

Day, week, and month views share the same repository queries. Dates and categories are labeled
as text as well as color. A monthly grid and selected-day list support calendar browsing.
Upcoming lists cover the next 90 days.

Repeat rules: Never, Weekly, Selected weekdays. Editing, cancelling, or deleting a recurring
event affects the entire series, including its historical occurrences. There are no individual
occurrence overrides, recurrence end dates, or external calendar synchronization in this phase.
Recurring events preserve wall-clock start time in their stored venue/device-at-creation time
zone. Duration remains elapsed time. Nonexistent DST start times advance to the next valid time;
ambiguous repeated times choose the first occurrence. Day stepping is calendar-aware.
Overnight events are included on every day they overlap. Ranges exclude their end boundary.

## Sports and media

Six sport categories include basketball, football, badminton, running, cycling, and swimming.
Seven challenges grant XP once each. Five basketball tutorials contain instructions, difficulty,
description, and safety guidance. Rewards show first-play, three-challenge, and all-challenge badges.

Highlights are original local text samples for professional, local-club, and amateur contexts.
No unlicensed footage, fabricated streaming endpoint, or misleading play button is provided.
Models accept optional authorized video URLs, but none are populated without rights review.

The private training gallery is explicitly a concept with an honest empty state; it does not
import, upload, publish, or share media. PrivateTrainingClip carries child ownership and parental
approval. Implement secure parent-approved access and storage before enabling real clips.

## Removal and data safety

Removed from active code: all sleep and hydration trackers/editors/history/visualizations,
journal-only cards/charts/badges/models/store, obsolete tabs, food fixture/model/dashboard cards,
and obsolete navigation destinations. Nutrition was only a preview in the inspected baseline.

Inspection established that WellnessStore was exclusively in-memory and had no database,
UserDefaults, file, cloud, or network storage. Journal badges did not grant XP. No persisted
journal records were found in the implementation, and no migration or data deletion was run.
Old in-memory entries already ceased to exist when the previous app process ended.

If another deployed version has persisted wellness records, do not run a destructive migration:
1. Inventory its actual store and schema before shipping this refactor to those users.
2. Preserve the original store unchanged and encrypted; keep it out of demo reset.
3. Offer a guardian-authorized export/archive path with retention and deletion choices.
4. Migrate only sports progress, verified against a backup, with stable child IDs and a versioned,
   reversible migration. Do not subtract historical XP merely because an old feature is hidden.
5. Require explicit approval before deleting any legacy records or applying destructive changes.

Demo reset requires Parent Profile confirmation and replaces only sports-v1.json. Corrupt or
unknown-version demo files are preserved: writes are blocked and an error is shown until an
explicit parent demo reset. The test suite checks preservation and failed-write atomicity.

Phase1Guide and Phase2Guide are historical implementation notes, not current navigation guidance.

## Future remote adapter requirements

Derive identity from authenticated sessions, never client-selected DemoIdentity. Verify
parent-child relationships server-side. Enforce event ownership/source and conversation membership
on reads, writes, and realtime subscriptions. Only authorized club staff may publish notices.
Use private media buckets and short-lived authorized access. Never ship service-role credentials.
Add server rate limits, blocking/report triage, audit trails, consent/retention controls, and
notification delivery scoped to verified recipients. Replace demo fixtures rather than merging
them into real accounts.

## Demonstration

1. Launch > Let's Go > Parent. Select Alex.
2. Schedule > Add Event. Enter Basketball Training, dates/times, location, linked child, and
   an optional repeat rule. Save. See it in Schedule and Home.
3. Open the family event > Edit. Change its time and mark Rescheduled. Save.
4. Parent Profile > Switch role > Kid. Open Schedule on the chosen date. The same event and
   revised time appear; no editing controls appear. Club-issued events remain read-only.
5. Child Club > Upcoming tournament registration. Read the full sample announcement.
6. Parent Messages > Sam & Taylor. Send text; it appears with a timestamp and Local only label.
7. Parent Messages > Sam & Alex. Send text, switch to Kid, and reply in the same family thread.
8. Child Sports > Practice 20 dribbles > I finished this challenge. Check XP, Home, and Rewards.
   Reopening the challenge cannot award XP again.
9. Home > Avatar Studio. Select a badge. It appears in the header and persists after relaunch.
10. Parent Profile > choose Riley, then switch roles to inspect the separate child progress.
11. Parent Profile > Reset sports demo > confirm to restore fictional seeds.

Also check Delete cancellation, cancelled-series display, weekly/monthly navigation, empty results,
keyboard scrolling in chats, VoiceOver labels, accessibility text sizes, and Reduce Motion.

## Build and tests

The app is built through Xcode BuildProject. The dependency-free Swift package compiles the exact
Core/Sports app sources and uses Swift Testing. Run with an Xcode Swift 6+ toolchain:

    DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer xcrun swift test

For restricted cache locations:

    DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer CLANG_MODULE_CACHE_PATH=/tmp/FitQuestClangCache SWIFTPM_MODULECACHE_OVERRIDE=/tmp/FitQuestSwiftCache xcrun swift test --scratch-path /tmp/FitQuestSportsBuild --cache-path /tmp/FitQuestPackageCache --config-path /tmp/FitQuestPackageConfig --security-path /tmp/FitQuestPackageSecurity --disable-sandbox

See the completion report for commands actually executed and their results.
