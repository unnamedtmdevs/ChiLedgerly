import Foundation

final class FinanceStorageService {
    static let shared = FinanceStorageService()

    private let transactionsKey = "chi_transactions"
    private let budgetsKey = "chi_budgets"
    private let goalsKey = "chi_goals"

    private init() {}

    // MARK: - Transactions

    func loadTransactions() -> [Transaction] {
        guard let data = UserDefaults.standard.data(forKey: transactionsKey),
              let transactions = try? JSONDecoder().decode([Transaction].self, from: data)
        else { return [] }
        return transactions
    }

    func saveTransactions(_ transactions: [Transaction]) {
        guard let data = try? JSONEncoder().encode(transactions) else { return }
        UserDefaults.standard.set(data, forKey: transactionsKey)
    }

    // MARK: - Budgets

    func loadBudgets() -> [Budget] {
        guard let data = UserDefaults.standard.data(forKey: budgetsKey),
              let budgets = try? JSONDecoder().decode([Budget].self, from: data)
        else { return [] }
        return budgets
    }

    func saveBudgets(_ budgets: [Budget]) {
        guard let data = try? JSONEncoder().encode(budgets) else { return }
        UserDefaults.standard.set(data, forKey: budgetsKey)
    }

    // MARK: - Goals

    func loadGoals() -> [Goal] {
        guard let data = UserDefaults.standard.data(forKey: goalsKey),
              let goals = try? JSONDecoder().decode([Goal].self, from: data)
        else { return [] }
        return goals
    }

    func saveGoals(_ goals: [Goal]) {
        guard let data = try? JSONEncoder().encode(goals) else { return }
        UserDefaults.standard.set(data, forKey: goalsKey)
    }

    // MARK: - Reset

    func resetAll() {
        UserDefaults.standard.removeObject(forKey: transactionsKey)
        UserDefaults.standard.removeObject(forKey: budgetsKey)
        UserDefaults.standard.removeObject(forKey: goalsKey)
    }
}
