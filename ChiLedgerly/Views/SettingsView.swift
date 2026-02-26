import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var financeVM: FinanceViewModel
    @EnvironmentObject var budgetVM: BudgetViewModel
    @Environment(\.presentationMode) var presentationMode

    @AppStorage("currencyCode") private var currencyCode: String = "USD"
    @AppStorage("highContrast") private var highContrast: Bool = false
    @State private var showResetConfirm = false

    private let currencies = ["USD", "EUR", "GBP", "JPY", "CAD", "AUD", "CHF", "CNY", "INR", "BRL"]

    var body: some View {
        NavigationView {
            ZStack {
                Theme.background.ignoresSafeArea()
                ScrollView(showsIndicators: false) {
                    VStack(spacing: Theme.s16) {
                        appearanceSection
                        currencySection
                        dataSection
                        aboutSection
                    }
                    .padding(.horizontal, Theme.s16)
                    .padding(.top, Theme.s8)
                    .padding(.bottom, Theme.s32)
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { presentationMode.wrappedValue.dismiss() }
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Theme.primary)
                }
            }
            .alert("Delete All Data", isPresented: $showResetConfirm) {
                Button("Delete Everything", role: .destructive) {
                    financeVM.resetAll()
                    budgetVM.resetAll()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This will permanently delete all transactions, budgets, and goals. This action cannot be undone.")
            }
        }
        .accentColor(Theme.primary)
    }

    // MARK: - Sections

    private var appearanceSection: some View {
        SettingsCard(title: "Appearance") {
            Toggle(isOn: $highContrast) {
                SettingsRowLabel(icon: "circle.lefthalf.filled", label: "High Contrast", color: Theme.primary)
            }
            .tint(Theme.primary)
        }
    }

    private var currencySection: some View {
        SettingsCard(title: "Currency") {
            HStack {
                SettingsRowLabel(icon: "dollarsign.circle.fill", label: "Display Currency", color: Theme.accent)
                Spacer()
                Picker("Currency", selection: $currencyCode) {
                    ForEach(currencies, id: \.self) { code in
                        Text(code).tag(code)
                    }
                }
                .pickerStyle(.menu)
                .foregroundColor(Theme.primary)
            }
        }
    }

    private var dataSection: some View {
        SettingsCard(title: "Data") {
            VStack(spacing: Theme.s12) {
                HStack {
                    SettingsRowLabel(icon: "chart.bar.fill", label: "Transactions", color: Theme.primary)
                    Spacer()
                    Text("\(financeVM.transactions.count)")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Theme.textSecondary)
                }

                Divider().background(Theme.background.opacity(0.5))

                Button {
                    showResetConfirm = true
                } label: {
                    HStack {
                        SettingsRowLabel(icon: "trash.fill", label: "Delete All Data", color: Theme.negative)
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.system(size: 12))
                            .foregroundColor(Theme.textSecondary.opacity(0.5))
                    }
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
    }

    private var aboutSection: some View {
        SettingsCard(title: "About") {
            VStack(spacing: Theme.s12) {
                HStack {
                    SettingsRowLabel(icon: "info.circle.fill", label: "Version", color: Theme.textSecondary)
                    Spacer()
                    Text("1.0.0")
                        .font(.system(size: 14))
                        .foregroundColor(Theme.textSecondary)
                }

                Divider().background(Theme.background.opacity(0.5))

                HStack {
                    SettingsRowLabel(icon: "lock.fill", label: "Privacy", color: Theme.textSecondary)
                    Spacer()
                    Text("Local only")
                        .font(.system(size: 14))
                        .foregroundColor(Theme.textSecondary)
                }

                Divider().background(Theme.background.opacity(0.5))

                HStack {
                    SettingsRowLabel(icon: "iphone", label: "Requires", color: Theme.textSecondary)
                    Spacer()
                    Text("iOS 15.6+")
                        .font(.system(size: 14))
                        .foregroundColor(Theme.textSecondary)
                }
            }
        }
    }
}

// MARK: - Supporting Views

struct SettingsCard<Content: View>: View {
    let title: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.s12) {
            Text(title)
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(Theme.textSecondary)
                .textCase(.uppercase)
                
                .padding(.leading, Theme.s4)
            VStack(spacing: Theme.s12) {
                content()
            }
            .padding(Theme.s16)
            .cardStyle()
        }
    }
}

struct SettingsRowLabel: View {
    let icon: String
    let label: String
    let color: Color

    var body: some View {
        HStack(spacing: Theme.s12) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundColor(color)
                .frame(width: 24)
            Text(label)
                .font(.system(size: 15))
                .foregroundColor(Theme.textPrimary)
        }
    }
}
