import Foundation
import SwiftUI
import Combine

final class FinanceViewModel: ObservableObject {
    @Published var transactions: [Transaction] = []
    @AppStorage("currencyCode") var currencyCode: String = "USD"

    private let storage = FinanceStorageService.shared

    // MARK: - Computed: All-time

    var currentBalance: Double {
        let income = transactions.filter { $0.type == .income }.reduce(0.0) { $0 + $1.amount }
        let expenses = transactions.filter { $0.type == .expense }.reduce(0.0) { $0 + $1.amount }
        return income - expenses
    }

    // MARK: - Computed: This month

    var monthlyIncome: Double {
        currentMonthTransactions(type: .income).reduce(0.0) { $0 + $1.amount }
    }

    var monthlyExpenses: Double {
        currentMonthTransactions(type: .expense).reduce(0.0) { $0 + $1.amount }
    }

    var savingsRate: Double {
        guard monthlyIncome > 0 else { return 0 }
        return max(0, (monthlyIncome - monthlyExpenses) / monthlyIncome)
    }

    // MARK: - Helpers

    func currentMonthTransactions(type: TransactionType? = nil) -> [Transaction] {
        monthTransactions(for: Date(), type: type)
    }

    func monthTransactions(for date: Date, type: TransactionType? = nil) -> [Transaction] {
        let cal = Calendar.current
        let year = cal.component(.year, from: date)
        let month = cal.component(.month, from: date)
        return transactions.filter {
            let y = cal.component(.year, from: $0.date)
            let m = cal.component(.month, from: $0.date)
            let matchDate = y == year && m == month
            if let t = type { return matchDate && $0.type == t }
            return matchDate
        }
    }

    var recentTransactions: [Transaction] {
        Array(transactions.sorted { $0.date > $1.date }.prefix(5))
    }

    var sortedTransactions: [Transaction] {
        transactions.sorted { $0.date > $1.date }
    }

    func currency(_ amount: Double) -> String {
        FormatterHelper.currency(amount, currencyCode: currencyCode)
    }

    // MARK: - CRUD

    func load() {
        transactions = storage.loadTransactions()
    }

    func add(_ transaction: Transaction) {
        transactions.append(transaction)
        storage.saveTransactions(transactions)
    }

    func update(_ transaction: Transaction) {
        guard let idx = transactions.firstIndex(where: { $0.id == transaction.id }) else { return }
        transactions[idx] = transaction
        storage.saveTransactions(transactions)
    }

    func delete(_ transaction: Transaction) {
        transactions.removeAll { $0.id == transaction.id }
        storage.saveTransactions(transactions)
    }

    func deleteAtOffsets(_ offsets: IndexSet, in list: [Transaction]) {
        let ids = offsets.map { list[$0].id }
        transactions.removeAll { ids.contains($0.id) }
        storage.saveTransactions(transactions)
    }

    func resetAll() {
        transactions = []
        storage.resetAll()
    }
}
