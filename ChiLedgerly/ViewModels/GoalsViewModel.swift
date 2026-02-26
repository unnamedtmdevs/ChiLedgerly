import Foundation
import SwiftUI
import Combine

final class GoalsViewModel: ObservableObject {
    @Published var goals: [Goal] = []

    private let storage = FinanceStorageService.shared

    func load() {
        goals = storage.loadGoals()
    }

    var activeGoals: [Goal] { goals.filter { !$0.isCompleted } }
    var completedGoals: [Goal] { goals.filter { $0.isCompleted } }

    func add(_ goal: Goal) {
        goals.append(goal)
        storage.saveGoals(goals)
    }

    func update(_ goal: Goal) {
        guard let idx = goals.firstIndex(where: { $0.id == goal.id }) else { return }
        goals[idx] = goal
        storage.saveGoals(goals)
    }

    func delete(_ goal: Goal) {
        goals.removeAll { $0.id == goal.id }
        storage.saveGoals(goals)
    }

    func addFunds(_ amount: Double, to goal: Goal) {
        var updated = goal
        updated.currentAmount = min(updated.currentAmount + amount, updated.targetAmount)
        update(updated)
    }

    func resetAll() {
        goals = []
    }
}
