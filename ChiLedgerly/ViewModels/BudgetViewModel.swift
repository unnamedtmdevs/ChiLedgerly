import Foundation
import SwiftUI
import Combine

final class BudgetViewModel: ObservableObject {
    @Published var budgets: [Budget] = []

    private let storage = FinanceStorageService.shared

    func load() {
        budgets = storage.loadBudgets()
    }

    // MARK: - Current Month

    func currentMonthBudgets() -> [Budget] {
        let cal = Calendar.current
        let now = Date()
        let month = cal.component(.month, from: now)
        let year = cal.component(.year, from: now)
        return budgets.filter { $0.month == month && $0.year == year }
    }

    // MARK: - Analytics

    func spentAmount(for budget: Budget, transactions: [Transaction]) -> Double {
        transactions.filter {
            $0.type == .expense &&
            $0.category == budget.category &&
            Calendar.current.component(.month, from: $0.date) == budget.month &&
            Calendar.current.component(.year, from: $0.date) == budget.year
        }.reduce(0.0) { $0 + $1.amount }
    }

    func remaining(for budget: Budget, transactions: [Transaction]) -> Double {
        budget.monthlyLimit - spentAmount(for: budget, transactions: transactions)
    }

    func progress(for budget: Budget, transactions: [Transaction]) -> Double {
        guard budget.monthlyLimit > 0 else { return 0 }
        return min(spentAmount(for: budget, transactions: transactions) / budget.monthlyLimit, 1.0)
    }

    func budgetsOnTrack(transactions: [Transaction]) -> Int {
        currentMonthBudgets().filter { progress(for: $0, transactions: transactions) < 0.8 }.count
    }

    // MARK: - CRUD

    func add(_ budget: Budget) {
        budgets.append(budget)
        storage.saveBudgets(budgets)
    }

    func update(_ budget: Budget) {
        guard let idx = budgets.firstIndex(where: { $0.id == budget.id }) else { return }
        budgets[idx] = budget
        storage.saveBudgets(budgets)
    }

    func delete(_ budget: Budget) {
        budgets.removeAll { $0.id == budget.id }
        storage.saveBudgets(budgets)
    }

    func resetAll() {
        budgets = []
    }
}
