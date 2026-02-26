import Foundation

struct Budget: Identifiable, Codable {
    let id: UUID
    var category: TransactionCategory
    var monthlyLimit: Double
    var month: Int
    var year: Int

    init(
        id: UUID = UUID(),
        category: TransactionCategory,
        monthlyLimit: Double,
        month: Int,
        year: Int
    ) {
        self.id = id
        self.category = category
        self.monthlyLimit = monthlyLimit
        self.month = month
        self.year = year
    }
}
