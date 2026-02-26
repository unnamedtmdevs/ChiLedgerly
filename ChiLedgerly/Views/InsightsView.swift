import SwiftUI

struct InsightsView: View {
    @EnvironmentObject var financeVM: FinanceViewModel
    @EnvironmentObject var budgetVM: BudgetViewModel

    private var analytics: AnalyticsService { AnalyticsService.shared }

    private var weeklySummary: WeeklySummary {
        analytics.weeklySummary(from: financeVM.transactions)
    }

    private var breakdown: [CategoryBreakdown] {
        analytics.categoryBreakdown(from: financeVM.currentMonthTransactions(), type: .expense)
    }

    private var tips: [FinancialTip] {
        analytics.generateTips(from: financeVM.transactions, budgets: budgetVM.budgets)
    }

    var body: some View {
        NavigationView {
            ZStack {
                Theme.background.ignoresSafeArea()
                ScrollView(showsIndicators: false) {
                    VStack(spacing: Theme.s16) {
                        weeklyCard
                        categoryCard
                        tipsCard
                    }
                    .padding(.horizontal, Theme.s16)
                    .padding(.top, Theme.s8)
                    .padding(.bottom, Theme.s32)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Text("Insights")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(Theme.textPrimary)
                }
            }
        }
        .accentColor(Theme.primary)
    }

    // MARK: - Weekly Card

    private var weeklyCard: some View {
        VStack(alignment: .leading, spacing: Theme.s16) {
            Text("Last 7 Days")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(Theme.textSecondary)

            HStack(spacing: Theme.s12) {
                InsightMetricTile(
                    label: "Income",
                    value: financeVM.currency(weeklySummary.totalIncome),
                    icon: "arrow.down.circle.fill",
                    color: Theme.accent
                )
                InsightMetricTile(
                    label: "Spent",
                    value: financeVM.currency(weeklySummary.totalExpenses),
                    icon: "arrow.up.circle.fill",
                    color: Theme.negative
                )
                InsightMetricTile(
                    label: "Saved",
                    value: FormatterHelper.percentage(weeklySummary.savingsRate),
                    icon: "star.fill",
                    color: Theme.primary
                )
            }

            if let topCategory = weeklySummary.topCategory {
                HStack(spacing: Theme.s8) {
                    Image(systemName: topCategory.icon)
                        .font(.system(size: 14))
                        .foregroundColor(Theme.primary)
                    Text("Top category this week:")
                        .font(.system(size: 13))
                        .foregroundColor(Theme.textSecondary)
                    Text(topCategory.rawValue)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(Theme.textPrimary)
                }
            }
        }
        .padding(Theme.s16)
        .cardStyle()
    }

    // MARK: - Category Breakdown

    private var categoryCard: some View {
        VStack(alignment: .leading, spacing: Theme.s16) {
            Text("This Month's Spending")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(Theme.textSecondary)

            if breakdown.isEmpty {
                EmptyStateInline(message: "No expense data for this month yet.")
            } else {
                VStack(spacing: Theme.s12) {
                    ForEach(breakdown.prefix(6)) { item in
                        CategoryBarRow(item: item, currencyCode: financeVM.currencyCode)
                    }
                }
            }
        }
        .padding(Theme.s16)
        .cardStyle()
    }

    // MARK: - Tips Card

    private var tipsCard: some View {
        VStack(alignment: .leading, spacing: Theme.s12) {
            Text("Financial Tips")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(Theme.textSecondary)

            ForEach(tips) { tip in
                TipRow(tip: tip)
            }
        }
        .padding(Theme.s16)
        .cardStyle()
    }
}

// MARK: - Supporting Views

struct InsightMetricTile: View {
    let label: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: Theme.s8) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(color)
            Text(value)
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(Theme.textPrimary)
                .minimumScaleFactor(0.7)
                .lineLimit(1)
            Text(label)
                .font(.system(size: 11))
                .foregroundColor(Theme.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Theme.s12)
        .background(Theme.background.opacity(0.5))
        .cornerRadius(Theme.cornerSm)
    }
}

struct CategoryBarRow: View {
    let item: CategoryBreakdown
    let currencyCode: String

    var body: some View {
        VStack(spacing: Theme.s6) {
            HStack {
                HStack(spacing: Theme.s8) {
                    Image(systemName: item.category.icon)
                        .font(.system(size: 13))
                        .foregroundColor(Theme.primary)
                        .frame(width: 20)
                    Text(item.category.rawValue)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(Theme.textPrimary)
                }
                Spacer()
                Text(FormatterHelper.currency(item.amount, currencyCode: currencyCode))
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(Theme.textPrimary)
                Text(FormatterHelper.percentage(item.percentage))
                    .font(.system(size: 12))
                    .foregroundColor(Theme.textSecondary)
                    .frame(width: 40, alignment: .trailing)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Theme.background.opacity(0.6))
                        .frame(height: 6)
                    Capsule()
                        .fill(Theme.primary)
                        .frame(width: geo.size.width * item.percentage, height: 6)
                        .animation(.easeOut(duration: 0.4), value: item.percentage)
                }
            }
            .frame(height: 6)
        }
    }
}

private extension Theme {
    static let s6: CGFloat = 6
}

struct TipRow: View {
    let tip: FinancialTip

    var body: some View {
        HStack(alignment: .top, spacing: Theme.s12) {
            ZStack {
                Circle()
                    .fill(Theme.primary.opacity(0.15))
                    .frame(width: 36, height: 36)
                Image(systemName: tip.icon)
                    .font(.system(size: 15))
                    .foregroundColor(Theme.primary)
            }
            VStack(alignment: .leading, spacing: Theme.s4) {
                Text(tip.title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(Theme.textPrimary)
                Text(tip.message)
                    .font(.system(size: 13))
                    .foregroundColor(Theme.textSecondary)
                    .lineSpacing(3)
            }
        }
        .padding(Theme.s12)
        .background(Theme.background.opacity(0.4))
        .cornerRadius(Theme.cornerSm)
    }
}
