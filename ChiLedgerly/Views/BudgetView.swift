import SwiftUI

struct BudgetView: View {
    @EnvironmentObject var financeVM: FinanceViewModel
    @EnvironmentObject var budgetVM: BudgetViewModel
    @State private var showAdd = false

    private var currentBudgets: [Budget] { budgetVM.currentMonthBudgets() }

    var body: some View {
        NavigationView {
            ZStack(alignment: .bottomTrailing) {
                Theme.background.ignoresSafeArea()

                VStack(spacing: 0) {
                    if currentBudgets.isEmpty {
                        emptyState
                    } else {
                        ScrollView(showsIndicators: false) {
                            VStack(spacing: Theme.s12) {
                                summaryCard
                                ForEach(currentBudgets) { budget in
                                    BudgetCard(
                                        budget: budget,
                                        spent: budgetVM.spentAmount(for: budget, transactions: financeVM.transactions),
                                        remaining: budgetVM.remaining(for: budget, transactions: financeVM.transactions),
                                        progress: budgetVM.progress(for: budget, transactions: financeVM.transactions),
                                        currencyCode: financeVM.currencyCode
                                    )
                                    .contextMenu {
                                        Button(role: .destructive) {
                                            budgetVM.delete(budget)
                                        } label: {
                                            Label("Delete", systemImage: "trash")
                                        }
                                    }
                                }
                            }
                            .padding(.horizontal, Theme.s16)
                            .padding(.top, Theme.s12)
                            .padding(.bottom, 96)
                        }
                    }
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
                        Text("Budget")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(Theme.textPrimary)
                    }
                }
            }
            .sheet(isPresented: $showAdd) {
                AddBudgetSheet(isPresented: $showAdd)
                    .environmentObject(budgetVM)
            }
        }
        .accentColor(Theme.primary)
    }

    // MARK: - Summary Card

    private var summaryCard: some View {
        let totalLimit = currentBudgets.reduce(0.0) { $0 + $1.monthlyLimit }
        let totalSpent = currentBudgets.reduce(0.0) { $0 + budgetVM.spentAmount(for: $1, transactions: financeVM.transactions) }
        let overallProgress = totalLimit > 0 ? min(totalSpent / totalLimit, 1.0) : 0.0

        return VStack(spacing: Theme.s12) {
            HStack {
                VStack(alignment: .leading, spacing: Theme.s4) {
                    Text("Total Budget")
                        .font(.system(size: 13))
                        .foregroundColor(Theme.textSecondary)
                    Text(FormatterHelper.currency(totalLimit, currencyCode: financeVM.currencyCode))
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(Theme.textPrimary)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: Theme.s4) {
                    Text("Spent")
                        .font(.system(size: 13))
                        .foregroundColor(Theme.textSecondary)
                    Text(FormatterHelper.currency(totalSpent, currencyCode: financeVM.currencyCode))
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(overallProgress >= 1.0 ? Theme.negative : Theme.primary)
                }
            }
            BudgetProgressBar(progress: overallProgress, height: 10)
            HStack {
                Text(FormatterHelper.percentage(overallProgress) + " used")
                    .font(.system(size: 12))
                    .foregroundColor(Theme.textSecondary)
                Spacer()
                Text(FormatterHelper.currency(max(0, totalLimit - totalSpent), currencyCode: financeVM.currencyCode) + " left")
                    .font(.system(size: 12))
                    .foregroundColor(Theme.accent)
            }
        }
        .padding(Theme.s16)
        .cardStyle()
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: Theme.s16) {
            Spacer()
            Image(systemName: "chart.pie")
                .font(.system(size: 56))
                .foregroundColor(Theme.textSecondary.opacity(0.4))
            Text("No budgets for this month")
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(Theme.textSecondary)
            Text("Tap + to create your first budget")
                .font(.system(size: 14))
                .foregroundColor(Theme.textSecondary.opacity(0.7))
            Spacer()
        }
    }

    private var fabButton: some View {
        Button { showAdd = true } label: {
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

// MARK: - Budget Card

struct BudgetCard: View {
    let budget: Budget
    let spent: Double
    let remaining: Double
    let progress: Double
    let currencyCode: String

    var isOverBudget: Bool { progress >= 1.0 }
    var isWarning: Bool { progress >= 0.8 && !isOverBudget }

    var body: some View {
        VStack(spacing: Theme.s12) {
            HStack(spacing: Theme.s12) {
                ZStack {
                    RoundedRectangle(cornerRadius: Theme.cornerSm)
                        .fill(categoryColor.opacity(0.2))
                        .frame(width: 44, height: 44)
                    Image(systemName: budget.category.icon)
                        .font(.system(size: 18))
                        .foregroundColor(categoryColor)
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text(budget.category.rawValue)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(Theme.textPrimary)
                    if isOverBudget {
                        Label("Over budget!", systemImage: "exclamationmark.triangle.fill")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundColor(Theme.negative)
                    } else if isWarning {
                        Label("Near limit", systemImage: "exclamationmark.circle.fill")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundColor(.orange)
                    }
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 3) {
                    Text(FormatterHelper.currency(spent, currencyCode: currencyCode))
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(isOverBudget ? Theme.negative : Theme.textPrimary)
                    Text("of " + FormatterHelper.currency(budget.monthlyLimit, currencyCode: currencyCode))
                        .font(.system(size: 12))
                        .foregroundColor(Theme.textSecondary)
                }
            }

            BudgetProgressBar(progress: progress, height: 8)

            HStack {
                Text(FormatterHelper.percentage(progress) + " used")
                    .font(.system(size: 12))
                    .foregroundColor(Theme.textSecondary)
                Spacer()
                Text(remaining >= 0
                     ? FormatterHelper.currency(remaining, currencyCode: currencyCode) + " left"
                     : FormatterHelper.currency(abs(remaining), currencyCode: currencyCode) + " over")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(remaining >= 0 ? Theme.accent : Theme.negative)
            }
        }
        .padding(Theme.s16)
        .cardStyle()
    }

    private var categoryColor: Color {
        isOverBudget ? Theme.negative : (isWarning ? .orange : Theme.primary)
    }
}

// MARK: - Add Budget Sheet

struct AddBudgetSheet: View {
    @Binding var isPresented: Bool
    @EnvironmentObject var budgetVM: BudgetViewModel

    @State private var category: TransactionCategory = .food
    @State private var limitText = ""

    private var limit: Double { Double(limitText) ?? 0 }
    private var isValid: Bool { limit > 0 }

    private var expenseCategories: [TransactionCategory] {
        TransactionCategory.allCases.filter { !$0.isIncomeCategory }
    }

    var body: some View {
        NavigationView {
            ZStack {
                Theme.background.ignoresSafeArea()
                VStack(spacing: Theme.s16) {
                    FormField(label: "Category") {
                        Picker("Category", selection: $category) {
                            ForEach(expenseCategories, id: \.self) { cat in
                                Label(cat.rawValue, systemImage: cat.icon).tag(cat)
                            }
                        }
                        .pickerStyle(.menu)
                        .foregroundColor(Theme.primary)
                    }

                    FormField(label: "Monthly Limit") {
                        TextField("0.00", text: $limitText)
                            .keyboardType(.decimalPad)
                            .foregroundColor(Theme.textPrimary)
                    }

                    Spacer()
                }
                .padding(Theme.s16)
            }
            .navigationTitle("New Budget")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { isPresented = false }
                        .foregroundColor(Theme.textSecondary)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        let cal = Calendar.current
                        let now = Date()
                        let budget = Budget(
                            category: category,
                            monthlyLimit: limit,
                            month: cal.component(.month, from: now),
                            year: cal.component(.year, from: now)
                        )
                        budgetVM.add(budget)
                        isPresented = false
                    }
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(isValid ? Theme.primary : Theme.textSecondary)
                    .disabled(!isValid)
                }
            }
        }
        .accentColor(Theme.primary)
    }
}
