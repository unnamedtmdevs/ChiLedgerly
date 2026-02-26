import Foundation
import SwiftUI
import Combine

struct OnboardingPage {
    let title: String
    let subtitle: String
    let icon: String
    let description: String
}

final class OnboardingViewModel: ObservableObject {
    @Published var currentPage: Int = 0

    let pages: [OnboardingPage] = [
        OnboardingPage(
            title: "Welcome to\nChiLedgerly",
            subtitle: "Your personal finance companion",
            icon: "chart.bar.fill",
            description: "Take full control of your money with intelligent tracking, smart budgeting, and powerful savings tools — all in one place."
        ),
        OnboardingPage(
            title: "Track Smarter",
            subtitle: "Every dollar, organized",
            icon: "arrow.up.arrow.down.circle.fill",
            description: "Log income and expenses by category. See exactly where your money goes at a glance, day by day."
        ),
        OnboardingPage(
            title: "Control Your Budget",
            subtitle: "Set limits. Stay on track.",
            icon: "chart.pie.fill",
            description: "Create monthly budgets per category and get real-time progress indicators when you're approaching your limits."
        ),
        OnboardingPage(
            title: "Build Savings Goals",
            subtitle: "Dream it. Save it.",
            icon: "star.fill",
            description: "Set financial goals with target amounts and deadlines. Watch your progress grow with every contribution."
        ),
        OnboardingPage(
            title: "Ready to Take Control",
            subtitle: "Your financial clarity starts now",
            icon: "checkmark.circle.fill",
            description: "ChiLedgerly gives you the tools to build better financial habits every single day."
        )
    ]

    var isLastPage: Bool { currentPage == pages.count - 1 }
    var currentPageData: OnboardingPage { pages[currentPage] }

    func nextPage() {
        if currentPage < pages.count - 1 {
            withAnimation(.easeInOut(duration: 0.3)) {
                currentPage += 1
            }
        }
    }
}
