import SwiftUI

/// Vector artwork that can be replaced by a production illustration.
struct MascotView: View {
    var size: CGFloat = 180

    var body: some View {
        ZStack {
            Circle().fill(FitQuestColors.mint.opacity(0.15))
                .frame(width: 190, height: 190)
            Ellipse().fill(FitQuestColors.ink.opacity(0.08))
                .frame(width: 120, height: 16).offset(y: 82)
            Capsule().fill(FitQuestColors.mint).frame(width: 30, height: 65)
                .rotationEffect(.degrees(45)).offset(x: -65, y: 12)
            Capsule().fill(FitQuestColors.mint).frame(width: 30, height: 65)
                .rotationEffect(.degrees(-55)).offset(x: 65, y: -4)
            Capsule().fill(FitQuestColors.action).frame(width: 30, height: 38).offset(x: -30, y: 68)
            Capsule().fill(FitQuestColors.action).frame(width: 30, height: 38).offset(x: 30, y: 68)
            RoundedRectangle(cornerRadius: 52)
                .fill(LinearGradient(colors: [Color(red: 0.55, green: 0.96, blue: 0.80), FitQuestColors.mint], startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: 132, height: 137)
            Capsule().fill(FitQuestColors.purple).frame(width: 126, height: 22).offset(y: -46)
            Image(systemName: "star.fill").font(.system(size: 23))
                .foregroundStyle(FitQuestColors.yellow).offset(y: -46)
            HStack(spacing: 30) {
                Capsule().frame(width: 9, height: 15)
                Capsule().frame(width: 9, height: 15)
            }.foregroundStyle(FitQuestColors.ink).offset(y: -12)
            HStack(spacing: 55) {
                Ellipse().frame(width: 19, height: 10)
                Ellipse().frame(width: 19, height: 10)
            }.foregroundStyle(FitQuestColors.coral.opacity(0.7)).offset(y: 6)
            Image(systemName: "mouth.fill").font(.system(size: 25))
                .foregroundStyle(FitQuestColors.ink).offset(y: 14)
            Image(systemName: "bolt.fill").font(.system(size: 26))
                .foregroundStyle(FitQuestColors.action).offset(y: 48)
            Image(systemName: "sparkle").font(.system(size: 29))
                .foregroundStyle(FitQuestColors.action).offset(x: -83, y: -64)
            Image(systemName: "star.fill").font(.system(size: 20))
                .foregroundStyle(FitQuestColors.yellow).offset(x: 86, y: 51)
        }
        .frame(width: 220, height: 200)
        .scaleEffect(size / 220)
        .frame(width: size, height: size * 200 / 220)
        .accessibilityHidden(true)
    }
}

#Preview { MascotView(size: 280) }
