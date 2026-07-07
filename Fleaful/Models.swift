import Foundation

/// A single item sold at a garage sale / flea market, tracking the asking
/// price vs the actual haggled sale price.
struct SaleItem: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var name: String
    var askingPrice: Double
    var soldPrice: Double
    var time: Date

    var discountAmount: Double {
        max(0, askingPrice - soldPrice)
    }

    var discountPercent: Double {
        guard askingPrice > 0 else { return 0 }
        return discountAmount / askingPrice
    }
}

/// A single sale-day event (e.g. "Saturday Garage Sale"), containing all
/// items sold that day.
struct SaleDay: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var name: String
    var date: Date
    var items: [SaleItem] = []

    var totalEarned: Double {
        items.reduce(0) { $0 + $1.soldPrice }
    }

    var totalAsked: Double {
        items.reduce(0) { $0 + $1.askingPrice }
    }

    var itemCount: Int {
        items.count
    }

    var averageDiscountPercent: Double {
        guard !items.isEmpty else { return 0 }
        let sum = items.reduce(0.0) { $0 + $1.discountPercent }
        return sum / Double(items.count)
    }

    /// Best haggle of the day: the item with the largest discount percent.
    var toughestHaggle: SaleItem? {
        items.max(by: { $0.discountPercent < $1.discountPercent })
    }
}
