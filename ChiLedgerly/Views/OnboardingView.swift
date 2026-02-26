import SwiftUI

struct OnboardingView: View {
    @Binding var hasOnboarded: Bool
    @StateObject private var vm = OnboardingViewModel()

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()

            VStack(spacing: 0) {
                TabView(selection: $vm.currentPage) {
                    ForEach(Array(vm.pages.enumerated()), id: \.offset) { index, page in
                        OnboardingPageView(page: page)
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut(duration: 0.3), value: vm.currentPage)

                VStack(spacing: Theme.s24) {
                    PageIndicator(count: vm.pages.count, current: vm.currentPage)

                    if vm.isLastPage {
                        Button {
                            withAnimation(.easeInOut(duration: 0.4)) {
                                hasOnboarded = true
                            }
                        } label: {
                            Text("Get Started")
                                .font(.system(size: 17, weight: .bold))
                                .foregroundColor(Theme.background)
                                .frame(maxWidth: .infinity)
                                .frame(height: 54)
                                .background(Theme.primary)
                                .cornerRadius(Theme.cornerMd)
                        }
                        .padding(.horizontal, Theme.s24)
                    } else {
                        HStack {
                            Button("Skip") {
                                withAnimation {
                                    hasOnboarded = true
                                }
                            }
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(Theme.textSecondary)

                            Spacer()

                            Button {
                                vm.nextPage()
                            } label: {
                                HStack(spacing: Theme.s8) {
                                    Text("Next")
                                        .font(.system(size: 15, weight: .semibold))
                                    Image(systemName: "arrow.right")
                                        .font(.system(size: 14, weight: .semibold))
                                }
                                .foregroundColor(Theme.background)
                                .padding(.horizontal, Theme.s24)
                                .frame(height: 48)
                                .background(Theme.primary)
                                .cornerRadius(Theme.cornerMd)
                            }
                        }
                        .padding(.horizontal, Theme.s24)
                    }
                }
                .padding(.bottom, Theme.s32)
            }
        }
    }
}

// MARK: - Page View

struct OnboardingPageView: View {
    let page: OnboardingPage

    var body: some View {
        VStack(spacing: Theme.s32) {
            Spacer()

            ZStack {
                Circle()
                    .fill(Theme.primary.opacity(0.15))
                    .frame(width: 160, height: 160)
                Circle()
                    .fill(Theme.primary.opacity(0.08))
                    .frame(width: 200, height: 200)
                Image(systemName: page.icon)
                    .font(.system(size: 72, weight: .medium))
                    .foregroundColor(Theme.primary)
            }

            VStack(spacing: Theme.s12) {
                Text(page.title)
                    .font(.system(size: 30, weight: .bold))
                    .foregroundColor(Theme.textPrimary)
                    .multilineTextAlignment(.center)
                    .lineLimit(3)

                Text(page.subtitle)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(Theme.primary)

                Text(page.description)
                    .font(.system(size: 15))
                    .foregroundColor(Theme.textSecondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .padding(.top, Theme.s4)
            }
            .padding(.horizontal, Theme.s32)

            Spacer()
            Spacer()
        }
    }
}

// MARK: - Page Indicator

struct PageIndicator: View {
    let count: Int
    let current: Int

    var body: some View {
        HStack(spacing: Theme.s8) {
            ForEach(0..<count, id: \.self) { i in
                Capsule()
                    .fill(i == current ? Theme.primary : Theme.textSecondary.opacity(0.4))
                    .frame(width: i == current ? 24 : 8, height: 8)
                    .animation(.easeInOut(duration: 0.3), value: current)
            }
        }
    }
}
