# FitQuest Kids

A native SwiftUI sports and club companion for children aged 8–13 and their families.
One app provides separate Child and Parent experiences with a colorful mascot, sports
challenges, shared schedules, club information, and private family communication.

**Current status:** a functioning, fictional, local demo. There is no production backend,
authentication, cross-device messaging, or public media sharing.

## Quick start

After the project has been published, replace `OWNER/REPOSITORY` with the actual GitHub path:

```sh
git clone https://github.com/OWNER/REPOSITORY.git FitQuestKids
cd FitQuestKids
open "FIT QUEST KIDS.xcodeproj"
```

Choose the **MyApp** scheme, select an installed **iPhone Simulator**, and press **Command-R**.
No API keys, paid developer membership, or signing team are needed for the Simulator.
This guide does not imply that a GitHub repository has already been created.

## Requirements

| Item | Requirement |
| --- | --- |
| Mac | Apple silicon Mac with a macOS version supported by your Xcode installation |
| Development baseline | Xcode **27.1**; use this version or a compatible newer version |
| macOS for Xcode 27.1 | macOS Tahoe **26.6 or later**, per Apple's compatibility table |
| App deployment target | **iOS 17.0+** |
| Simulator | An iOS Simulator runtime installed through Xcode |
| Physical device | iPhone on iOS 17+, supported by your installed Xcode, with Developer Mode enabled |
| Device signing | Your own Apple Account and Personal Team, or your organization's development team |
| Tests | Xcode's Swift toolchain with Swift Testing support; run on the Mac |

The project uses the current Xcode project format and modern compiler settings; older Xcode
versions have not been verified. The iOS deployment minimum is not the required Xcode version.
The preparation environment uses Xcode 27.1 on macOS 27.0.1.
Consult [Apple's Xcode requirements](https://developer.apple.com/xcode/system-requirements/)
and [Xcode 27 release notes](https://developer.apple.com/documentation/xcode-release-notes/xcode-27-release-notes)
before selecting another toolchain.

## Project entry point and layout

Open **`FIT QUEST KIDS.xcodeproj`** for app development. There is no separate top-level
`.xcworkspace` to open. The workspace inside the project bundle is normal Xcode metadata.

```text
FIT QUEST KIDS.xcodeproj/        App project; target and shared scheme: MyApp
  xcshareddata/xcschemes/       Portable build/run/profile/archive scheme
MyApp/
  App/                         Root state and role selection
  Core/                        Design system, components, navigation, sports repositories
  Features/                    Child, Parent, Sports, Club, Schedule, Messages, Rewards
  Resources/                   Demo fixtures and implementation guides
  Assets.xcassets/              App assets
Package.swift                  Separate dependency-free core test harness
Tests/FitQuestSportsCoreTests/  Swift Testing business-logic tests
```

The source folder is synchronized with Xcode's project navigator. Keep source files and assets
inside their existing folders. `ContentView` hosts `FitQuestRootView`; `MyApp.swift` is the
application entry point. The installed app's current product name is **MyApp**.

## Implemented features

- **Child:** Home, Sports, Schedule, Club, and Messages tabs; Profile, Rewards, and Avatar Studio.
- **Parent:** Home, Schedule, Club, Messages, and Profile, with linked-child selection.
- Basketball, football, badminton, running, cycling, and swimming categories; sports challenges,
  persistent XP, achievements, and basketball skill tutorials.
- Shared daily, weekly, and monthly calendars; family event creation, editing, deletion,
  cancellation, rescheduling, and weekly/selected-weekday recurrence.
- Read-only sample club schedules and announcements, club details, and local update preferences.
- Authorized local conversations with timestamps, unread counts, search, and message sending.
  Child messaging is limited to the linked parent; the coach information thread is read-only.
- Device-local persistence for editable demo records, progress, avatar choices, and read state.
- Scalable text, labeled controls, and motion-aware interactions.

Recurring event changes apply to the **whole series**. Highlights are original text samples,
not streamed footage. The private clip gallery is an explicitly labeled concept with no
upload/sharing implementation. Sleep, hydration, and nutrition tracking are no longer active.

## Build and run in the Simulator

1. Install Xcode and open it once to complete component installation and accept its license.
2. Open `FIT QUEST KIDS.xcodeproj`.
3. Select **MyApp** in the scheme picker.
4. Select an installed iPhone Simulator as the run destination, rather than **My Mac** or
   **Any iOS Device**. Download an iOS runtime in **Xcode > Settings > Components**
   (called **Platforms** in some Xcode releases) if needed.
5. Press **Command-B** to build or **Command-R** to build and run.
6. In the app, choose **Let's Go!**, then **I'm a Kid** or **I'm a Parent**.

Use **Profile > Switch role** to move between experiences. A family event created by the parent
appears in the selected linked child's calendar because both roles use one repository.

Optional command-line build, from the repository root:

```sh
DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer xcodebuild \
  -project "FIT QUEST KIDS.xcodeproj" \
  -scheme MyApp \
  -configuration Debug \
  -destination 'generic/platform=iOS Simulator' \
  -derivedDataPath /tmp/FitQuestKidsDerivedData \
  CODE_SIGNING_ALLOWED=NO build
```

This generic destination builds but does not launch a Simulator. Adjust `DEVELOPER_DIR` if
Xcode is installed elsewhere; using it per command does not change the machine's global selection.

## Install on your own iPhone

1. Connect your iPhone to the Mac, unlock it, and accept **Trust This Computer** if prompted.
2. In **Xcode > Settings > Apple Accounts** (or **Accounts**), add your own Apple Account.
   A free account's **Personal Team** is suitable for local development of this demo.
3. In the project editor, select **TARGETS > MyApp > Signing & Capabilities**.
4. Keep **Automatically manage signing** enabled. If Xcode shows **Set Up Signing**, use it.
5. Select **your** Personal Team or authorized organization team. No team is pinned in the project.
6. Set a unique development bundle identifier, for example
   `com.yourname.fitquestkids.dev`. The checked-in identifier is a development placeholder;
   another teammate's team may already have registered that identifier.
7. Select your connected iPhone as the run destination. Allow Xcode to register the device,
   create a development certificate, and download a provisioning profile when prompted.
8. On the iPhone, open **Settings > Privacy & Security > Developer Mode**, enable it,
   restart when prompted, and confirm enabling it after the restart. If the option is missing,
   first pair the phone with Xcode and attempt a device run.
9. Press **Command-R**. Keep the phone unlocked during installation. If iOS requests developer
   trust, follow its prompt under **Settings > General > VPN & Device Management**.

Automatic signing uses your local account and Keychain; never exchange signing certificates,
private keys, passwords, or provisioning profiles in the repository. Personal Team provisioning
is for local development and may expire or have device/app limits; rebuild from Xcode when needed.
TestFlight/App Store distribution requires the appropriate paid program membership and setup.

See Apple's [device-running guide](https://developer.apple.com/documentation/xcode/running-your-app-on-simulated-or-physical-devices),
[Developer Mode guide](https://developer.apple.com/documentation/xcode/enabling-developer-mode-on-a-device),
and [membership comparison](https://developer.apple.com/support/compare-memberships/).

**Keep personal signing changes out of pull requests.** Xcode can write team and bundle-ID
changes into the tracked `project.pbxproj`; `.gitignore` cannot ignore individual settings
inside that file. Review the diff and stage only intended shared changes. Do not ignore the
project file or replace another developer's team. No signing configuration files are required.
Changing a bundle identifier creates a separate app installation and separate demo data.

## Dependencies, configuration, and tests

The app uses Apple's **Swift, SwiftUI, Foundation, Observation, and SF Symbols**.
The package test harness uses **Swift Testing**. There are **no third-party Swift packages**,
CocoaPods, Carthage dependencies, binary frameworks, or external code-generation steps.

`Package.swift` builds the same `MyApp/Core/Sports` sources independently for core tests.
It is not a second app entry point and does not need to be added as an app dependency.
From the repository root:

```sh
DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer xcrun swift package resolve
DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer xcrun swift test
```

No external packages need downloading or authenticating. There is currently no `Package.resolved`
because there are no remote dependencies. If dependencies are added, commit their resolution file;
the ignore rules intentionally preserve it and shared SwiftPM schemes.

The **MyApp** scheme builds/runs the app and supports profiling, analysis, and archiving.
It has no app test target: run the package command above, or open `Package.swift` separately
in Xcode to run its tests. Core tests cover schedule CRUD and permissions, recurrence and time
boundaries, announcements, messaging authorization and ordering, persistence, and XP.

There are **no required API keys, environment variables, Secrets.swift, backend accounts, or
private configuration files**. No example credential file is necessary for this version.
Do not put real secrets into Swift source or asset catalogs. If configuration is introduced later,
commit only a sanitized example and document how developers supply their own local values.

## Demo data and privacy

Alex, Riley, Sam, the club, coaches, and other conversation participants are fictional.
Role selection is **not authentication**. Messages stay on the device; they do not reach
another person's phone. Reports are stored locally and do not contact a moderation service.
Club-update preferences do not enable push notifications.

Editable records are stored in the app sandbox at
`Application Support/FitQuestFictionalDemo/sports-v1.json`. iOS writes use file protection.
Use fictional information only. A clean installation seeds its own demo. Rebuilding with the
same bundle identifier normally preserves existing data.

**Parent Profile > Reset sports demo** is an explicit, confirmed reset of this demo only.
Do not reset, uninstall, or delete app data as a routine build fix. Legacy archival guidance
and future server-side authorization requirements are in
[SportsRefactorGuide](MyApp/Resources/SportsRefactorGuide.md).
Phase 1 and Phase 2 guides are historical and describe superseded navigation.

## Troubleshooting

| Symptom | Action |
| --- | --- |
| “Signing requires a development team” | Select your own team in MyApp > Signing & Capabilities, with automatic signing enabled. |
| Bundle identifier cannot be registered | Choose a unique development bundle ID associated with your team. |
| No matching provisioning profile / certificate | Check the Apple Account login, network connection, team, device registration, and automatic signing. Let Xcode repair signing; do not download a teammate's private keys. |
| Device is unavailable or Developer Mode is disabled | Unlock and trust the device, pair it with Xcode, enable Developer Mode, restart and confirm. Check Xcode supports that iOS version. |
| Simulator runtime is missing | Install the required iOS runtime in Xcode Settings and choose a specific iPhone Simulator. |
| “xcodebuild requires Xcode” / active directory is CommandLineTools | Use the per-command `DEVELOPER_DIR` prefix shown above, or choose the installed Xcode in Settings > Locations > Command Line Tools. |
| Project format or compiler settings are unsupported | Use the documented Xcode baseline or a compatible newer release; do not downgrade the project format blindly. |
| Package test modules cannot be found | Run `swift test` from the repository root using Xcode's toolchain. The app scheme does not contain the package test target. |
| Build succeeds but Run is unavailable | Choose an actual iPhone Simulator or physical iPhone rather than a generic build destination. |
| Stale build/compiler errors after changing Xcode | Use Product > Clean Build Folder and rebuild; if necessary clear only this project's DerivedData, not app data or configuration. |
| Messages do not reach teammates | Expected: messaging is local-only, with no backend or authenticated remote accounts. |
| Local demo storage error | Preserve the file if its contents matter. The app deliberately blocks overwriting unreadable records; reset only with explicit intent to discard the demo. |

## Contributing

After cloning an existing hosted repository:

1. Update your local default branch from the remote (use the team's actual default branch name).
2. Create a focused branch, for example `git switch -c feature/schedule-polish`.
3. Keep changes scoped. Preserve the design system, child-safety boundaries, and shared repository.
4. Build with **MyApp** on an iPhone Simulator and run `swift test`. Check affected role flows.
5. Review `git status` and `git diff`. Stage intended files individually; exclude personal signing
   changes, local user state, environment files, certificates, credentials, and generated output.
6. Commit and push your branch when you are ready, then open a pull request describing the problem,
   solution, verification, and relevant screenshots. Request teammate review before merging.

Keep `project.pbxproj`, source, assets, the shared `MyApp.xcscheme`, `Package.swift`, and any future
`Package.resolved` under version control. Avoid changing shared project settings for a personal setup.
The root `.gitignore` excludes build caches, `xcuserdata`, local environment/private configuration,
and signing material. Ignore rules do not remove files already tracked by Git; review existing
tracked files before publishing. No Git initialization, commit, or push is performed by setup.

## Preparation verification

Checked on December 11, 2026 with Xcode 27.1 (27A9275):

- Xcode `BuildProject`: app build succeeded with no reported errors.
- `xcodebuild -list -project "FIT QUEST KIDS.xcodeproj"`: found MyApp target and scheme.
- `swift package resolve`: succeeded using fresh temporary cache/configuration directories;
  there are no external package dependencies.
- `swift test`: all **20 Swift Testing tests passed** using the same fresh scratch directory.
- Shared scheme XML and ignore rules checked; source, assets, project metadata, shared schemes,
  and dependency resolution files remain eligible for version control.

Physical iPhone signing/installation with a teammate's account has not been verified.
Each developer must complete the account, unique bundle-ID, device trust, and Developer Mode
steps above. This was local verification, not a claim of testing on a separate clean Mac.
