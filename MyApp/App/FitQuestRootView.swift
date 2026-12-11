import SwiftUI

struct FitQuestRootView: View {
    @State private var sports = SportsStore()
    @State private var role: DemoRole?
    @State private var onboardingPath: [String] = []

    var body: some View {
        Group {
            switch role {
            case .child:
                ChildTabs { role = nil }
            case .parent:
                ParentTabs { role = nil }
            case nil:
                NavigationStack(path: $onboardingPath) {
                    WelcomeView { onboardingPath = ["roles"] }
                        .navigationDestination(for: String.self) { _ in
                            RoleSelectionView { role = $0 }
                        }
                }
            }
        }
        .environment(sports)
        .safeAreaInset(edge: .top) {
            if let message = sports.storageError {
                Text(message).font(.footnote).padding().background(FitQuestColors.yellow)
            }
        }
        .tint(FitQuestColors.action)
        .font(FitQuestTypography.body)
        .preferredColorScheme(.light)
    }
}
