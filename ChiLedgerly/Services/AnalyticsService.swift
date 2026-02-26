import Foundation

struct WeeklySummary {
    let totalIncome: Double
    let totalExpenses: Double
    let topCategory: TransactionCategory?
    let savingsRate: Double
}

struct CategoryBreakdown: Identifiable {
    let id = UUID()
    let category: TransactionCategory
    let amount: Double
    let percentage: Double
    let count: Int
}

struct FinancialTip: Identifiable {
    let id = UUID()
    let title: String
    let message: String
    let icon: String
}

final class AnalyticsService {
    static let shared = AnalyticsService()
    private init() {}

    func categoryBreakdown(from transactions: [Transaction], type: TransactionType = .expense) -> [CategoryBreakdown] {
        let filtered = transactions.filter { $0.type == type }
        let total = filtered.reduce(0.0) { $0 + $1.amount }
        guard total > 0 else { return [] }

        var categoryTotals: [TransactionCategory: (Double, Int)] = [:]
        for t in filtered {
            let existing = categoryTotals[t.category] ?? (0.0, 0)
            categoryTotals[t.category] = (existing.0 + t.amount, existing.1 + 1)
        }

        return categoryTotals.map { category, data in
            CategoryBreakdown(
                category: category,
                amount: data.0,
                percentage: data.0 / total,
                count: data.1
            )
        }.sorted { $0.amount > $1.amount }
    }

    func weeklySummary(from transactions: [Transaction]) -> WeeklySummary {
        let oneWeekAgo = Calendar.current.date(byAdding: .day, value: -7, to: Date()) ?? Date()
        let weekly = transactions.filter { $0.date >= oneWeekAgo }

        let income = weekly.filter { $0.type == .income }.reduce(0.0) { $0 + $1.amount }
        let expenses = weekly.filter { $0.type == .expense }.reduce(0.0) { $0 + $1.amount }
        let breakdown = categoryBreakdown(from: weekly)
        let savingsRate = income > 0 ? max(0, (income - expenses) / income) : 0

        return WeeklySummary(
            totalIncome: income,
            totalExpenses: expenses,
            topCategory: breakdown.first?.category,
            savingsRate: savingsRate
        )
    }

    func generateTips(from transactions: [Transaction], budgets: [Budget]) -> [FinancialTip] {
        var tips: [FinancialTip] = []

        let breakdown = categoryBreakdown(from: transactions)
        if let top = breakdown.first, top.percentage > 0.4 {
            tips.append(FinancialTip(
                title: "High \(top.category.rawValue) Spending",
                message: "You're spending \(Int(top.percentage * 100))% on \(top.category.rawValue). Consider reviewing this category.",
                icon: top.category.icon
            ))
        }

        let totalIncome = transactions.filter { $0.type == .income }.reduce(0.0) { $0 + $1.amount }
        let totalExpenses = transactions.filter { $0.type == .expense }.reduce(0.0) { $0 + $1.amount }

        if totalIncome > 0 {
            let savingsRate = (totalIncome - totalExpenses) / totalIncome
            if savingsRate < 0.1 {
                tips.append(FinancialTip(
                    title: "Low Savings Rate",
                    message: "Try to save at least 20% of your income. Consider setting a savings goal.",
                    icon: "piggybank.fill"
                ))
            } else if savingsRate >= 0.3 {
                tips.append(FinancialTip(
                    title: "Great Savings Habit",
                    message: "You're saving \(Int(savingsRate * 100))% of your income. Keep it up!",
                    icon: "star.fill"
                ))
            }
        }

        if breakdown.count > 4 {
            tips.append(FinancialTip(
                title: "Diversified Spending",
                message: "Your spending spans \(breakdown.count) categories. Review where you can trim.",
                icon: "chart.pie.fill"
            ))
        }

        if tips.isEmpty {
            tips.append(FinancialTip(
                title: "Start Tracking",
                message: "Add your first transactions to receive personalized financial insights.",
                icon: "plus.circle.fill"
            ))
        }

        return tips
    }
}
