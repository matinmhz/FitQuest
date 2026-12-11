# FitQuest Kids — Phase 1

## Run
Select the MyApp scheme and an installed iPhone simulator, then press Command-R.
The iOS deployment minimum is 17.0. If Xcode reports a missing simulator runtime,
install it in Xcode Settings > Components, then select a compatible simulator.

## Structure
- MyApp.swift retains the original application entry point.
- ContentView.swift hosts App/FitQuestRootView.swift.
- App owns the in-memory onboarding path and selected demo role.
- Core/Navigation owns independent child and parent tabs and demo profile/settings.
- Core/DesignSystem defines colors, typography, spacing, surfaces and platform navigation styling.
- Core/Components contains reusable controls, cards, empty states and native mascot artwork.
- Core/Models contains small immutable display models.
- Features contains onboarding, child and parent views.
- Resources/DemoData.swift supplies all fictional profile, quest, activity and meal fixtures.

View-local state is sufficient for this phase; no service layer or artificial view models are needed.
Future mutable feature logic can use Observable view models. No dependencies, authentication,
network calls, tracking, or sensitive persistence are included. DemoRole controls presentation only.
The palette intentionally uses a light appearance, with darker semantic text and action colors.

## Manual checks
1. Cold launch shows Welcome. Let's Go opens role selection; Back returns to Welcome.
2. Choose Kid. Check all five tabs, adventure details and navigation back.
3. Profile > Exit Demo returns to role selection. Choose Parent.
4. Check all four parent tabs. Empty-state Back to Home buttons select Home.
5. Settings > Exit Demo returns to role selection. Reentering either role starts at Home.
6. Relaunch returns to Welcome; no role or profile data persists.
7. Check small and large iPhones, landscape, and accessibility Dynamic Type sizes.
8. With VoiceOver, verify reading order, button names, sample XP and weekly chart summary.
9. With Reduce Motion enabled, Welcome appears without the entrance movement.

## Verification
The iOS Simulator build passed using Xcode BuildProject. The issue navigator reported
no warnings or errors. Runtime/visual testing was blocked by the missing iOS Simulator
27.1 platform. Main screen and component SwiftUI previews are provided for inspection
once a runtime is installed. No test target existed; this phase adds no nontrivial pure logic.
