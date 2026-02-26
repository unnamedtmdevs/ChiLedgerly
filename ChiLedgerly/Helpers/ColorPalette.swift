import SwiftUI

enum Theme {
    // MARK: - Core Colors
    static let background   = Color("AppBackground")
    static let card         = Color("CardBackground")
    static let primary      = Color("PrimaryYellow")
    static let accent       = Color("AccentGreen")
    static let negative     = Color("NegativeRed")
    static let textPrimary  = Color("TextPrimary")
    static let textSecondary = Color("TextSecondary")

    // MARK: - Spacing
    static let s4:  CGFloat = 4
    static let s8:  CGFloat = 8
    static let s12: CGFloat = 12
    static let s16: CGFloat = 16
    static let s20: CGFloat = 20
    static let s24: CGFloat = 24
    static let s32: CGFloat = 32

    // MARK: - Corner Radii
    static let cornerSm: CGFloat = 8
    static let cornerMd: CGFloat = 14
    static let cornerLg: CGFloat = 20

    // MARK: - Shadow
    static let shadowRadius: CGFloat = 8
    static let shadowY: CGFloat = 4
    static let shadowColor = Color.black.opacity(0.25)
}

// MARK: - View Modifiers

struct CardStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(Theme.card)
            .cornerRadius(Theme.cornerMd)
            .shadow(color: Theme.shadowColor, radius: Theme.shadowRadius, x: 0, y: Theme.shadowY)
    }
}

extension View {
    func cardStyle() -> some View {
        modifier(CardStyle())
    }
}

// MARK: - Progress Bar

struct BudgetProgressBar: View {
    let progress: Double
    let height: CGFloat

    init(progress: Double, height: CGFloat = 8) {
        self.progress = min(max(progress, 0), 1)
        self.height = height
    }

    private var barColor: Color {
        if progress >= 1.0 { return Theme.negative }
        if progress >= 0.8 { return Color.orange }
        return Theme.primary
    }

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Theme.background.opacity(0.6))
                    .frame(height: height)
                Capsule()
                    .fill(barColor)
                    .frame(width: geo.size.width * progress, height: height)
                    .animation(.easeOut(duration: 0.4), value: progress)
            }
        }
        .frame(height: height)
    }
}

// MARK: - Goal Progress Ring

struct GoalProgressRing: View {
    let progress: Double
    let size: CGFloat

    init(progress: Double, size: CGFloat = 56) {
        self.progress = min(max(progress, 0), 1)
        self.size = size
    }

    var body: some View {
        ZStack {
            Circle()
                .stroke(Theme.background.opacity(0.6), lineWidth: 5)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(progress >= 1 ? Theme.accent : Theme.primary, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.easeOut(duration: 0.5), value: progress)
        }
        .frame(width: size, height: size)
    }
}
