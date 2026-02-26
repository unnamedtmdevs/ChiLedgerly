import SwiftUI

struct ContentView: View {
    @AppStorage("hasOnboarded") private var hasOnboarded = false
    @StateObject private var financeVM = FinanceViewModel()
    @StateObject private var budgetVM = BudgetViewModel()
    @StateObject private var goalsVM = GoalsViewModel()

    var body: some View {
        Group {
            if hasOnboarded {
                MainTabView()
                    .environmentObject(financeVM)
                    .environmentObject(budgetVM)
                    .environmentObject(goalsVM)
            } else {
                OnboardingView(hasOnboarded: $hasOnboarded)
            }
        }
        .onAppear {
            financeVM.load()
            budgetVM.load()
            goalsVM.load()
        }
    }
}

// MARK: - Main Tab View

struct MainTabView: View {
    @EnvironmentObject var financeVM: FinanceViewModel
    @EnvironmentObject var budgetVM: BudgetViewModel
    @EnvironmentObject var goalsVM: GoalsViewModel

    init() {
        let tabBarAppearance = UITabBarAppearance()
        tabBarAppearance.configureWithOpaqueBackground()
        tabBarAppearance.backgroundColor = UIColor(red: 0.243, green: 0.267, blue: 0.392, alpha: 1.0)
        tabBarAppearance.stackedLayoutAppearance.normal.iconColor = UIColor(red: 0.690, green: 0.706, blue: 0.800, alpha: 1.0)
        tabBarAppearance.stackedLayoutAppearance.normal.titleTextAttributes = [
            .foregroundColor: UIColor(red: 0.690, green: 0.706, blue: 0.800, alpha: 1.0)
        ]
        tabBarAppearance.stackedLayoutAppearance.selected.iconColor = UIColor(red: 0.988, green: 0.769, blue: 0.094, alpha: 1.0)
        tabBarAppearance.stackedLayoutAppearance.selected.titleTextAttributes = [
            .foregroundColor: UIColor(red: 0.988, green: 0.769, blue: 0.094, alpha: 1.0)
        ]
        UITabBar.appearance().standardAppearance = tabBarAppearance
        UITabBar.appearance().scrollEdgeAppearance = tabBarAppearance

        let navAppearance = UINavigationBarAppearance()
        navAppearance.configureWithOpaqueBackground()
        navAppearance.backgroundColor = UIColor(red: 0.243, green: 0.267, blue: 0.392, alpha: 1.0)
        navAppearance.shadowColor = .clear
        UINavigationBar.appearance().standardAppearance = navAppearance
        UINavigationBar.appearance().scrollEdgeAppearance = navAppearance
        UINavigationBar.appearance().compactAppearance = navAppearance
    }

    var body: some View {
        TabView {
            DashboardView()
                .tabItem {
                    Label("Dashboard", systemImage: "house.fill")
                }
                .environmentObject(financeVM)
                .environmentObject(budgetVM)
                .environmentObject(goalsVM)

            TransactionView()
                .tabItem {
                    Label("Transactions", systemImage: "arrow.up.arrow.down.circle.fill")
                }
                .environmentObject(financeVM)

            BudgetView()
                .tabItem {
                    Label("Budget", systemImage: "chart.pie.fill")
                }
                .environmentObject(financeVM)
                .environmentObject(budgetVM)

            GoalsView()
                .tabItem {
                    Label("Goals", systemImage: "star.fill")
                }
                .environmentObject(goalsVM)
                .environmentObject(financeVM)

            InsightsView()
                .tabItem {
                    Label("Insights", systemImage: "lightbulb.fill")
                }
                .environmentObject(financeVM)
                .environmentObject(budgetVM)
        }
        .accentColor(Theme.primary)
    }
}
