import SwiftUI

struct DashboardView: View {
    @EnvironmentObject var financeVM: FinanceViewModel
    @EnvironmentObject var budgetVM: BudgetViewModel
    @State private var showAddTransaction = false
    @State private var showSettings = false

    var body: some View {
        NavigationView {
            ZStack(alignment: .bottomTrailing) {
                Theme.background.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: Theme.s16) {
                        balanceCard
                        incomeExpenseRow
                        budgetHealthCard
                        recentTransactionsCard
                    }
                    .padding(.horizontal, Theme.s16)
                    .padding(.bottom, 96)
                }

                fabButton
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(FormatterHelper.monthYear())
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(Theme.textSecondary)
                        Text("Dashboard")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(Theme.textPrimary)
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showSettings = true
                    } label: {
                        Image(systemName: "gearshape.fill")
                            .font(.system(size: 18))
                            .foregroundColor(Theme.textSecondary)
                    }
                }
            }
            .sheet(isPresented: $showAddTransaction) {
                AddTransactionSheet(isPresented: $showAddTransaction)
                    .environmentObject(financeVM)
            }
            .sheet(isPresented: $showSettings) {
                SettingsView()
                    .environmentObject(financeVM)
                    .environmentObject(budgetVM)
            }
        }
        .accentColor(Theme.primary)
    }

    // MARK: - Balance Card

    private var balanceCard: some View {
        VStack(spacing: Theme.s16) {
            VStack(spacing: Theme.s8) {
                Text("Total Balance")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Theme.textSecondary)
                Text(financeVM.currency(financeVM.currentBalance))
                    .font(.system(size: 40, weight: .bold))
                    .foregroundColor(financeVM.currentBalance >= 0 ? Theme.textPrimary : Theme.negative)
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)
            }

            HStack(spacing: Theme.s4) {
                Image(systemName: "calendar")
                    .font(.system(size: 12))
                Text(FormatterHelper.monthYear())
                    .font(.system(size: 13, weight: .medium))
            }
            .foregroundColor(Theme.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Theme.s24)
        .padding(.horizontal, Theme.s20)
        .cardStyle()
        .padding(.top, Theme.s8)
    }

    // MARK: - Income / Expense Row

    private var incomeExpenseRow: some View {
        HStack(spacing: Theme.s12) {
            StatTile(
                title: "Income",
                value: financeVM.currency(financeVM.monthlyIncome),
                icon: "arrow.down.circle.fill",
                iconColor: Theme.accent
            )
            StatTile(
                title: "Expenses",
                value: financeVM.currency(financeVM.monthlyExpenses),
                icon: "arrow.up.circle.fill",
                iconColor: Theme.negative
            )
        }
    }

    // MARK: - Budget Health

    private var budgetHealthCard: some View {
        let currentBudgets = budgetVM.currentMonthBudgets()
        let onTrack = budgetVM.budgetsOnTrack(transactions: financeVM.transactions)
        let total = currentBudgets.count

        return VStack(alignment: .leading, spacing: Theme.s12) {
            Text("Financial Health")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(Theme.textSecondary)

            HStack(spacing: Theme.s16) {
                VStack(alignment: .leading, spacing: Theme.s4) {
                    Text("Savings Rate")
                        .font(.system(size: 13))
                        .foregroundColor(Theme.textSecondary)
                    Text(FormatterHelper.percentage(financeVM.savingsRate))
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(financeVM.savingsRate >= 0.2 ? Theme.accent : Theme.primary)
                }

                Spacer()

                Rectangle()
                    .fill(Theme.textSecondary.opacity(0.2))
                    .frame(width: 1, height: 40)

                VStack(alignment: .trailing, spacing: Theme.s4) {
                    Text("Budgets OK")
                        .font(.system(size: 13))
                        .foregroundColor(Theme.textSecondary)
                    Text(total > 0 ? "\(onTrack)/\(total)" : "—")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(Theme.textPrimary)
                }
            }
        }
        .padding(Theme.s16)
        .cardStyle()
    }

    // MARK: - Recent Transactions

    private var recentTransactionsCard: some View {
        VStack(alignment: .leading, spacing: Theme.s12) {
            HStack {
                Text("Recent Transactions")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(Theme.textSecondary)
                Spacer()
            }

            if financeVM.recentTransactions.isEmpty {
                EmptyStateInline(message: "No transactions yet.\nTap + to add your first one.")
            } else {
                VStack(spacing: 1) {
                    ForEach(financeVM.recentTransactions) { tx in
                        TransactionRow(transaction: tx, currencyCode: financeVM.currencyCode)
                        if tx.id != financeVM.recentTransactions.last?.id {
                            Divider().background(Theme.background.opacity(0.5))
                        }
                    }
                }
            }
        }
        .padding(Theme.s16)
        .cardStyle()
    }

    // MARK: - FAB

    private var fabButton: some View {
        Button {
            showAddTransaction = true
        } label: {
            Image(systemName: "plus")
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(Theme.background)
                .frame(width: 60, height: 60)
                .background(Theme.primary)
                .clipShape(Circle())
                .shadow(color: Theme.primary.opacity(0.5), radius: 12, x: 0, y: 6)
        }
        .padding(.trailing, Theme.s24)
        .padding(.bottom, Theme.s32)
    }
}

// MARK: - Supporting Components

struct StatTile: View {
    let title: String
    let value: String
    let icon: String
    let iconColor: Color

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.s8) {
            HStack(spacing: Theme.s8) {
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundColor(iconColor)
                Text(title)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(Theme.textSecondary)
            }
            Text(value)
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(Theme.textPrimary)
                .minimumScaleFactor(0.7)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.s16)
        .cardStyle()
    }
}

struct TransactionRow: View {
    let transaction: Transaction
    let currencyCode: String

    var body: some View {
        HStack(spacing: Theme.s12) {
            ZStack {
                Circle()
                    .fill(transaction.type == .income ? Theme.accent.opacity(0.2) : Theme.negative.opacity(0.15))
                    .frame(width: 40, height: 40)
                Image(systemName: transaction.category.icon)
                    .font(.system(size: 16))
                    .foregroundColor(transaction.type == .income ? Theme.accent : Theme.negative)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(transaction.title)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(Theme.textPrimary)
                    .lineLimit(1)
                Text(transaction.category.rawValue)
                    .font(.system(size: 12))
                    .foregroundColor(Theme.textSecondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text((transaction.type == .income ? "+" : "-") + FormatterHelper.currency(transaction.amount, currencyCode: currencyCode))
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(transaction.type == .income ? Theme.accent : Theme.textPrimary)
                Text(FormatterHelper.dayMonth(transaction.date))
                    .font(.system(size: 12))
                    .foregroundColor(Theme.textSecondary)
            }
        }
        .padding(.vertical, Theme.s8)
    }
}

struct EmptyStateInline: View {
    let message: String

    var body: some View {
        VStack(spacing: Theme.s8) {
            Image(systemName: "tray")
                .font(.system(size: 32))
                .foregroundColor(Theme.textSecondary.opacity(0.5))
            Text(message)
                .font(.system(size: 14))
                .foregroundColor(Theme.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Theme.s24)
    }
}
