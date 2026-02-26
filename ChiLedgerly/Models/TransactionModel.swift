import Foundation

enum TransactionType: String, Codable, CaseIterable {
    case income = "income"
    case expense = "expense"
}

enum TransactionCategory: String, Codable, CaseIterable {
    case food = "Food"
    case transport = "Transport"
    case housing = "Housing"
    case entertainment = "Entertainment"
    case health = "Health"
    case shopping = "Shopping"
    case education = "Education"
    case utilities = "Utilities"
    case salary = "Salary"
    case freelance = "Freelance"
    case investment = "Investment"
    case other = "Other"

    var icon: String {
        switch self {
        case .food: return "fork.knife"
        case .transport: return "car.fill"
        case .housing: return "house.fill"
        case .entertainment: return "tv.fill"
        case .health: return "heart.fill"
        case .shopping: return "bag.fill"
        case .education: return "book.fill"
        case .utilities: return "bolt.fill"
        case .salary: return "banknote.fill"
        case .freelance: return "briefcase.fill"
        case .investment: return "chart.line.uptrend.xyaxis"
        case .other: return "ellipsis.circle.fill"
        }
    }

    var isIncomeCategory: Bool {
        switch self {
        case .salary, .freelance, .investment: return true
        default: return false
        }
    }
}

struct Transaction: Identifiable, Codable {
    let id: UUID
    var title: String
    var amount: Double
    var type: TransactionType
    var category: TransactionCategory
    var date: Date
    var note: String

    init(
        id: UUID = UUID(),
        title: String,
        amount: Double,
        type: TransactionType,
        category: TransactionCategory,
        date: Date = Date(),
        note: String = ""
    ) {
        self.id = id
        self.title = title
        self.amount = amount
        self.type = type
        self.category = category
        self.date = date
        self.note = note
    }
}
