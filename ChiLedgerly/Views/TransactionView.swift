import SwiftUI

struct TransactionView: View {
    @EnvironmentObject var financeVM: FinanceViewModel
    @State private var filterType: TransactionType? = nil
    @State private var showAdd = false
    @State private var selectedTransaction: Transaction? = nil

    private var filtered: [Transaction] {
        let all = financeVM.sortedTransactions
        guard let type = filterType else { return all }
        return all.filter { $0.type == type }
    }

    var body: some View {
        NavigationView {
            ZStack(alignment: .bottomTrailing) {
                Theme.background.ignoresSafeArea()

                VStack(spacing: 0) {
                    filterTabs
                        .padding(.horizontal, Theme.s16)
                        .padding(.top, Theme.s12)

                    if filtered.isEmpty {
                        Spacer()
                        VStack(spacing: Theme.s16) {
                            Image(systemName: "receipt")
                                .font(.system(size: 56))
                                .foregroundColor(Theme.textSecondary.opacity(0.4))
                            Text("No transactions found")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(Theme.textSecondary)
                        }
                        Spacer()
                    } else {
                        ScrollView(showsIndicators: false) {
                            LazyVStack(spacing: Theme.s8) {
                                ForEach(filtered) { tx in
                                    TransactionCard(transaction: tx, currencyCode: financeVM.currencyCode) {
                                        selectedTransaction = tx
                                    }
                                    .padding(.horizontal, Theme.s16)
                                }
                            }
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
                    Text("Transactions")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(Theme.textPrimary)
                }
            }
            .sheet(isPresented: $showAdd) {
                AddTransactionSheet(isPresented: $showAdd)
                    .environmentObject(financeVM)
            }
            .sheet(item: $selectedTransaction) { tx in
                EditTransactionSheet(transaction: tx, isPresented: $selectedTransaction)
                    .environmentObject(financeVM)
            }
        }
        .accentColor(Theme.primary)
    }

    private var filterTabs: some View {
        HStack(spacing: Theme.s8) {
            FilterTab(title: "All", isSelected: filterType == nil) { filterType = nil }
            FilterTab(title: "Income", isSelected: filterType == .income) { filterType = .income }
            FilterTab(title: "Expenses", isSelected: filterType == .expense) { filterType = .expense }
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

// MARK: - Filter Tab

struct FilterTab: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 14, weight: isSelected ? .semibold : .regular))
                .foregroundColor(isSelected ? Theme.background : Theme.textSecondary)
                .padding(.horizontal, Theme.s16)
                .frame(height: 36)
                .background(isSelected ? Theme.primary : Theme.card)
                .cornerRadius(Theme.cornerSm)
        }
    }
}

// MARK: - Transaction Card

struct TransactionCard: View {
    let transaction: Transaction
    let currencyCode: String
    let onTap: () -> Void
    @EnvironmentObject var financeVM: FinanceViewModel

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: Theme.s12) {
                ZStack {
                    RoundedRectangle(cornerRadius: Theme.cornerSm)
                        .fill(transaction.type == .income ? Theme.accent.opacity(0.2) : Theme.negative.opacity(0.15))
                        .frame(width: 44, height: 44)
                    Image(systemName: transaction.category.icon)
                        .font(.system(size: 18))
                        .foregroundColor(transaction.type == .income ? Theme.accent : Theme.negative)
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text(transaction.title)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(Theme.textPrimary)
                        .lineLimit(1)
                    HStack(spacing: Theme.s4) {
                        Text(transaction.category.rawValue)
                        if !transaction.note.isEmpty {
                            Text("·")
                            Text(transaction.note)
                                .lineLimit(1)
                        }
                    }
                    .font(.system(size: 12))
                    .foregroundColor(Theme.textSecondary)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 3) {
                    Text((transaction.type == .income ? "+" : "-") + FormatterHelper.currency(transaction.amount, currencyCode: currencyCode))
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(transaction.type == .income ? Theme.accent : Theme.textPrimary)
                    Text(FormatterHelper.shortDate(transaction.date))
                        .font(.system(size: 11))
                        .foregroundColor(Theme.textSecondary)
                }

                Image(systemName: "chevron.right")
                    .font(.system(size: 12))
                    .foregroundColor(Theme.textSecondary.opacity(0.5))
            }
            .padding(Theme.s16)
        }
        .buttonStyle(PlainButtonStyle())
        .cardStyle()
        .contextMenu {
            Button(role: .destructive) {
                financeVM.delete(transaction)
            } label: {
                Label("Delete", systemImage: "trash")
            }
        }
    }
}

// MARK: - Add Transaction Sheet

struct AddTransactionSheet: View {
    @Binding var isPresented: Bool
    @EnvironmentObject var financeVM: FinanceViewModel

    @State private var title = ""
    @State private var amountText = ""
    @State private var type: TransactionType = .expense
    @State private var category: TransactionCategory = .food
    @State private var date = Date()
    @State private var note = ""
    @FocusState private var focusedField: Field?

    enum Field { case title, amount, note }

    private var amount: Double { Double(amountText) ?? 0 }
    private var isValid: Bool { !title.isEmpty && amount > 0 }

    var body: some View {
        NavigationView {
            ZStack {
                Theme.background.ignoresSafeArea()
                ScrollView(showsIndicators: false) {
                    VStack(spacing: Theme.s16) {
                        typeSelector
                        formSection
                    }
                    .padding(Theme.s16)
                }
            }
            .navigationTitle("Add Transaction")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { isPresented = false }
                        .foregroundColor(Theme.textSecondary)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        let tx = Transaction(
                            title: title,
                            amount: amount,
                            type: type,
                            category: category,
                            date: date,
                            note: note
                        )
                        financeVM.add(tx)
                        isPresented = false
                    }
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(isValid ? Theme.primary : Theme.textSecondary)
                    .disabled(!isValid)
                }
            }
            .onAppear {
                category = type == .income ? .salary : .food
            }
        }
        .accentColor(Theme.primary)
    }

    private var typeSelector: some View {
        HStack(spacing: 0) {
            ForEach(TransactionType.allCases, id: \.self) { t in
                Button {
                    type = t
                    category = t == .income ? .salary : .food
                } label: {
                    Text(t == .income ? "Income" : "Expense")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(type == t ? Theme.background : Theme.textSecondary)
                        .frame(maxWidth: .infinity)
                        .frame(height: 44)
                        .background(type == t ? (t == .income ? Theme.accent : Theme.primary) : Theme.card)
                }
            }
        }
        .cornerRadius(Theme.cornerSm)
        .animation(.easeInOut(duration: 0.2), value: type)
    }

    private var formSection: some View {
        VStack(spacing: Theme.s12) {
            FormField(label: "Title") {
                TextField("e.g. Grocery run", text: $title)
                    .foregroundColor(Theme.textPrimary)
                    .focused($focusedField, equals: .title)
            }

            FormField(label: "Amount") {
                HStack {
                    Text(financeVM.currencyCode)
                        .foregroundColor(Theme.textSecondary)
                    TextField("0.00", text: $amountText)
                        .keyboardType(.decimalPad)
                        .foregroundColor(Theme.textPrimary)
                        .focused($focusedField, equals: .amount)
                }
            }

            FormField(label: "Category") {
                Picker("Category", selection: $category) {
                    ForEach(TransactionCategory.allCases.filter {
                        type == .income ? $0.isIncomeCategory : !$0.isIncomeCategory
                    }, id: \.self) { cat in
                        Label(cat.rawValue, systemImage: cat.icon).tag(cat)
                    }
                }
                .pickerStyle(.menu)
                .foregroundColor(Theme.primary)
            }

            FormField(label: "Date") {
                DatePicker("", selection: $date, displayedComponents: .date)
                    .labelsHidden()
                    .colorScheme(.dark)
            }

            FormField(label: "Note (optional)") {
                TextField("Add a note...", text: $note)
                    .foregroundColor(Theme.textPrimary)
                    .focused($focusedField, equals: .note)
            }
        }
    }
}

// MARK: - Edit Transaction Sheet

struct EditTransactionSheet: View {
    let transaction: Transaction
    @Binding var isPresented: Transaction?
    @EnvironmentObject var financeVM: FinanceViewModel

    @State private var title: String
    @State private var amountText: String
    @State private var type: TransactionType
    @State private var category: TransactionCategory
    @State private var date: Date
    @State private var note: String

    init(transaction: Transaction, isPresented: Binding<Transaction?>) {
        self.transaction = transaction
        self._isPresented = isPresented
        _title = State(initialValue: transaction.title)
        _amountText = State(initialValue: String(transaction.amount))
        _type = State(initialValue: transaction.type)
        _category = State(initialValue: transaction.category)
        _date = State(initialValue: transaction.date)
        _note = State(initialValue: transaction.note)
    }

    private var amount: Double { Double(amountText) ?? 0 }
    private var isValid: Bool { !title.isEmpty && amount > 0 }

    var body: some View {
        NavigationView {
            ZStack {
                Theme.background.ignoresSafeArea()
                ScrollView(showsIndicators: false) {
                    VStack(spacing: Theme.s12) {
                        FormField(label: "Title") {
                            TextField("Title", text: $title)
                                .foregroundColor(Theme.textPrimary)
                        }
                        FormField(label: "Amount") {
                            TextField("0.00", text: $amountText)
                                .keyboardType(.decimalPad)
                                .foregroundColor(Theme.textPrimary)
                        }
                        FormField(label: "Category") {
                            Picker("Category", selection: $category) {
                                ForEach(TransactionCategory.allCases, id: \.self) { cat in
                                    Label(cat.rawValue, systemImage: cat.icon).tag(cat)
                                }
                            }
                            .pickerStyle(.menu)
                            .foregroundColor(Theme.primary)
                        }
                        FormField(label: "Date") {
                            DatePicker("", selection: $date, displayedComponents: .date)
                                .labelsHidden()
                                .colorScheme(.dark)
                        }
                        FormField(label: "Note") {
                            TextField("Note", text: $note)
                                .foregroundColor(Theme.textPrimary)
                        }

                        Button(role: .destructive) {
                            financeVM.delete(transaction)
                            isPresented = nil
                        } label: {
                            Label("Delete Transaction", systemImage: "trash")
                                .font(.system(size: 15, weight: .medium))
                                .foregroundColor(Theme.negative)
                                .frame(maxWidth: .infinity)
                                .frame(height: 50)
                                .background(Theme.negative.opacity(0.15))
                                .cornerRadius(Theme.cornerSm)
                        }
                    }
                    .padding(Theme.s16)
                }
            }
            .navigationTitle("Edit Transaction")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { isPresented = nil }
                        .foregroundColor(Theme.textSecondary)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        var updated = transaction
                        updated.title = title
                        updated.amount = amount
                        updated.type = type
                        updated.category = category
                        updated.date = date
                        updated.note = note
                        financeVM.update(updated)
                        isPresented = nil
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

// MARK: - Form Field

struct FormField<Content: View>: View {
    let label: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.s8) {
            Text(label)
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(Theme.textSecondary)
                .textCase(.uppercase)
                
            content()
                .padding(Theme.s12)
                .background(Theme.card)
                .cornerRadius(Theme.cornerSm)
        }
    }
}
