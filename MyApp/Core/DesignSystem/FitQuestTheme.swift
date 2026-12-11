import SwiftUI

enum FitQuestColors {
    static let purple = Color(red: 139/255, green: 92/255, blue: 246/255)
    static let mint = Color(red: 45/255, green: 212/255, blue: 191/255)
    static let yellow = Color(red: 250/255, green: 204/255, blue: 21/255)
    static let coral = Color(red: 251/255, green: 113/255, blue: 133/255)
    static let sky = Color(red: 56/255, green: 189/255, blue: 248/255)
    static let ink = Color(red: 0.16, green: 0.13, blue: 0.25)
    static let secondaryText = Color(red: 0.38, green: 0.35, blue: 0.44)
    static let action = Color(red: 0.36, green: 0.19, blue: 0.72)
    static let background = Color(red: 0.99, green: 0.98, blue: 0.96)
    static let surface = Color.white
}

enum FitQuestTypography {
    static let hero = Font.system(.largeTitle, design: .rounded, weight: .heavy)
    static let title = Font.system(.title2, design: .rounded, weight: .bold)
    static let headline = Font.system(.headline, design: .rounded, weight: .bold)
    static let body = Font.system(.body, design: .rounded)
    static let caption = Font.system(.caption, design: .rounded, weight: .semibold)
}

enum FitQuestSpacing {
    static let small: CGFloat = 8
    static let medium: CGFloat = 16
    static let large: CGFloat = 24
    static let section: CGFloat = 32
}

enum FitQuestRadius {
    static let card: CGFloat = 24
    static let button: CGFloat = 18
}

struct AppBackground: View {
    var body: some View {
        FitQuestColors.background
            .overlay(alignment: .topTrailing) {
                Circle().fill(FitQuestColors.purple.opacity(0.07))
                    .frame(width: 280, height: 280).blur(radius: 40)
                    .offset(x: 100, y: -140)
            }
            .ignoresSafeArea()
            .accessibilityHidden(true)
    }
}

struct CardSurface: ViewModifier {
    var color: Color = FitQuestColors.surface

    func body(content: Content) -> some View {
        content
            .padding(FitQuestSpacing.large)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(color, in: RoundedRectangle(cornerRadius: FitQuestRadius.card))
            .overlay {
                RoundedRectangle(cornerRadius: FitQuestRadius.card)
                    .strokeBorder(FitQuestColors.ink.opacity(0.05))
            }
            .shadow(color: FitQuestColors.ink.opacity(0.04), radius: 16, y: 6)
    }
}

struct PageContent<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: FitQuestSpacing.large) {
                content
            }
            .padding(FitQuestSpacing.large)
            .frame(maxWidth: 680)
            .frame(maxWidth: .infinity)
        }
        .background { AppBackground() }
        .foregroundStyle(FitQuestColors.ink)
    }
}
