import SwiftUI

struct GoalsView: View {
    @EnvironmentObject var goalsVM: GoalsViewModel
    @EnvironmentObject var financeVM: FinanceViewModel
    @State private var showAdd = false
    @State private var selectedGoal: Goal? = nil

    var body: some View {
        NavigationView {
            ZStack(alignment: .bottomTrailing) {
                Theme.background.ignoresSafeArea()

                if goalsVM.goals.isEmpty {
                    emptyState
                } else {
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: Theme.s12) {
                            if !goalsVM.activeGoals.isEmpty {
                                sectionHeader("Active Goals")
                                ForEach(goalsVM.activeGoals) { goal in
                                    GoalCard(goal: goal, currencyCode: financeVM.currencyCode)
                                        .onTapGesture { selectedGoal = goal }
                                        .contextMenu {
                                            Button(role: .destructive) {
                                                goalsVM.delete(goal)
                                            } label: {
                                                Label("Delete", systemImage: "trash")
                                            }
                                        }
                                }
                            }

                            if !goalsVM.completedGoals.isEmpty {
                                sectionHeader("Completed")
                                ForEach(goalsVM.completedGoals) { goal in
                                    GoalCard(goal: goal, currencyCode: financeVM.currencyCode)
                                        .contextMenu {
                                            Button(role: .destructive) {
                                                goalsVM.delete(goal)
                                            } label: {
                                                Label("Delete", systemImage: "trash")
                                            }
                                        }
                                }
                            }
                        }
                        .padding(.horizontal, Theme.s16)
                        .padding(.top, Theme.s12)
                        .padding(.bottom, 96)
                    }
                }

                fabButton
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Text("Goals")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(Theme.textPrimary)
                }
            }
            .sheet(isPresented: $showAdd) {
                AddGoalSheet(isPresented: $showAdd)
                    .environmentObject(goalsVM)
            }
            .sheet(item: $selectedGoal) { goal in
                GoalDetailSheet(goal: goal, isPresented: $selectedGoal)
                    .environmentObject(goalsVM)
                    .environmentObject(financeVM)
            }
        }
        .accentColor(Theme.primary)
    }

    private func sectionHeader(_ text: String) -> some View {
        HStack {
            Text(text)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(Theme.textSecondary)
                .textCase(.uppercase)
                
            Spacer()
        }
    }

    private var emptyState: some View {
        VStack(spacing: Theme.s16) {
            Spacer()
            Image(systemName: "star.circle")
                .font(.system(size: 56))
                .foregroundColor(Theme.textSecondary.opacity(0.4))
            Text("No savings goals yet")
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(Theme.textSecondary)
            Text("Tap + to create your first goal")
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

// MARK: - Goal Card

struct GoalCard: View {
    let goal: Goal
    let currencyCode: String

    var body: some View {
        VStack(spacing: Theme.s12) {
            HStack(spacing: Theme.s12) {
                ZStack {
                    Circle()
                        .fill(goal.isCompleted ? Theme.accent.opacity(0.2) : Theme.primary.opacity(0.15))
                        .frame(width: 48, height: 48)
                    Image(systemName: goal.icon)
                        .font(.system(size: 20))
                        .foregroundColor(goal.isCompleted ? Theme.accent : Theme.primary)
                }

                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(goal.title)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(Theme.textPrimary)
                            .lineLimit(1)
                        if goal.isCompleted {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 14))
                                .foregroundColor(Theme.accent)
                        }
                    }
                    Text(goal.isCompleted ? "Goal reached!" : "\(goal.daysRemaining) days left")
                        .font(.system(size: 12))
                        .foregroundColor(goal.isCompleted ? Theme.accent : Theme.textSecondary)
                }

                Spacer()

                GoalProgressRing(progress: goal.progress, size: 48)
                    .overlay(
                        Text("\(Int(goal.progress * 100))%")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(Theme.textPrimary)
                    )
            }

            VStack(spacing: Theme.s8) {
                BudgetProgressBar(progress: goal.progress, height: 8)
                HStack {
                    Text(FormatterHelper.currency(goal.currentAmount, currencyCode: currencyCode))
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(goal.isCompleted ? Theme.accent : Theme.primary)
                    Spacer()
                    Text("of " + FormatterHelper.currency(goal.targetAmount, currencyCode: currencyCode))
                        .font(.system(size: 13))
                        .foregroundColor(Theme.textSecondary)
                }
            }
        }
        .padding(Theme.s16)
        .cardStyle()
    }
}

// MARK: - Goal Detail Sheet

struct GoalDetailSheet: View {
    let goal: Goal
    @Binding var isPresented: Goal?
    @EnvironmentObject var goalsVM: GoalsViewModel
    @EnvironmentObject var financeVM: FinanceViewModel

    @State private var depositText = ""
    private var depositAmount: Double { Double(depositText) ?? 0 }
    private var isValid: Bool { depositAmount > 0 && depositAmount <= (goal.targetAmount - goal.currentAmount) }

    var body: some View {
        NavigationView {
            ZStack {
                Theme.background.ignoresSafeArea()
                VStack(spacing: Theme.s16) {
                    goalHeader
                    addFundsSection

                    Button(role: .destructive) {
                        goalsVM.delete(goal)
                        isPresented = nil
                    } label: {
                        Label("Delete Goal", systemImage: "trash")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(Theme.negative)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(Theme.negative.opacity(0.15))
                            .cornerRadius(Theme.cornerSm)
                    }
                    .padding(.top, Theme.s8)

                    Spacer()
                }
                .padding(Theme.s16)
            }
            .navigationTitle(goal.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") { isPresented = nil }
                        .foregroundColor(Theme.textSecondary)
                }
            }
        }
        .accentColor(Theme.primary)
    }

    private var goalHeader: some View {
        VStack(spacing: Theme.s16) {
            GoalProgressRing(progress: goal.progress, size: 100)
                .overlay(
                    VStack(spacing: 2) {
                        Text("\(Int(goal.progress * 100))%")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(Theme.textPrimary)
                        Text("done")
                            .font(.system(size: 11))
                            .foregroundColor(Theme.textSecondary)
                    }
                )

            HStack(spacing: Theme.s32) {
                VStack(spacing: Theme.s4) {
                    Text("Saved")
                        .font(.system(size: 12))
                        .foregroundColor(Theme.textSecondary)
                    Text(FormatterHelper.currency(goal.currentAmount, currencyCode: financeVM.currencyCode))
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(Theme.accent)
                }
                VStack(spacing: Theme.s4) {
                    Text("Target")
                        .font(.system(size: 12))
                        .foregroundColor(Theme.textSecondary)
                    Text(FormatterHelper.currency(goal.targetAmount, currencyCode: financeVM.currencyCode))
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(Theme.textPrimary)
                }
                VStack(spacing: Theme.s4) {
                    Text("Days Left")
                        .font(.system(size: 12))
                        .foregroundColor(Theme.textSecondary)
                    Text(goal.isCompleted ? "Done!" : "\(goal.daysRemaining)")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(goal.isCompleted ? Theme.accent : Theme.primary)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(Theme.s16)
            .cardStyle()
        }
    }

    private var addFundsSection: some View {
        VStack(spacing: Theme.s12) {
            FormField(label: "Add Funds") {
                HStack {
                    Text(financeVM.currencyCode)
                        .foregroundColor(Theme.textSecondary)
                    TextField("0.00", text: $depositText)
                        .keyboardType(.decimalPad)
                        .foregroundColor(Theme.textPrimary)
                }
            }

            Button {
                goalsVM.addFunds(depositAmount, to: goal)
                depositText = ""
                isPresented = nil
            } label: {
                Text("Add \(depositAmount > 0 ? FormatterHelper.currency(depositAmount, currencyCode: financeVM.currencyCode) : "Funds")")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(Theme.background)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(isValid ? Theme.accent : Theme.card)
                    .cornerRadius(Theme.cornerSm)
            }
            .disabled(!isValid)
        }
    }
}

// MARK: - Add Goal Sheet

struct AddGoalSheet: View {
    @Binding var isPresented: Bool
    @EnvironmentObject var goalsVM: GoalsViewModel

    @State private var title = ""
    @State private var targetText = ""
    @State private var deadline = Calendar.current.date(byAdding: .month, value: 6, to: Date()) ?? Date()
    @State private var icon = "star.fill"

    private let icons = [
        "star.fill", "house.fill", "car.fill", "airplane",
        "briefcase.fill", "gift.fill", "graduationcap.fill",
        "heart.fill", "gamecontroller.fill", "camera.fill"
    ]

    private var target: Double { Double(targetText) ?? 0 }
    private var isValid: Bool { !title.isEmpty && target > 0 }

    var body: some View {
        NavigationView {
            ZStack {
                Theme.background.ignoresSafeArea()
                ScrollView(showsIndicators: false) {
                    VStack(spacing: Theme.s16) {
                        FormField(label: "Goal Name") {
                            TextField("e.g. Emergency Fund", text: $title)
                                .foregroundColor(Theme.textPrimary)
                        }

                        FormField(label: "Target Amount") {
                            TextField("0.00", text: $targetText)
                                .keyboardType(.decimalPad)
                                .foregroundColor(Theme.textPrimary)
                        }

                        FormField(label: "Deadline") {
                            DatePicker("", selection: $deadline, in: Date()..., displayedComponents: .date)
                                .labelsHidden()
                                .colorScheme(.dark)
                        }

                        VStack(alignment: .leading, spacing: Theme.s8) {
                            Text("Icon")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(Theme.textSecondary)
                                .textCase(.uppercase)
                                
                            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 5), spacing: Theme.s12) {
                                ForEach(icons, id: \.self) { i in
                                    Button {
                                        icon = i
                                    } label: {
                                        Image(systemName: i)
                                            .font(.system(size: 22))
                                            .foregroundColor(icon == i ? Theme.background : Theme.textSecondary)
                                            .frame(width: 48, height: 48)
                                            .background(icon == i ? Theme.primary : Theme.card)
                                            .cornerRadius(Theme.cornerSm)
                                    }
                                }
                            }
                        }
                    }
                    .padding(Theme.s16)
                }
            }
            .navigationTitle("New Goal")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { isPresented = false }
                        .foregroundColor(Theme.textSecondary)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        let goal = Goal(title: title, targetAmount: target, deadline: deadline, icon: icon)
                        goalsVM.add(goal)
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
