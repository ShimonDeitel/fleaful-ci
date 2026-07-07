import XCTest
@testable import Fleaful

final class FleafulTests: XCTestCase {
    func testDiscountAmountComputesCorrectly() {
        let item = SaleItem(name: "Lamp", askingPrice: 20, soldPrice: 15, time: Date())
        XCTAssertEqual(item.discountAmount, 5, accuracy: 0.001)
        XCTAssertEqual(item.discountPercent, 0.25, accuracy: 0.001)
    }

    func testDiscountNeverNegativeWhenSoldAboveAsking() {
        let item = SaleItem(name: "Lamp", askingPrice: 20, soldPrice: 25, time: Date())
        XCTAssertEqual(item.discountAmount, 0, accuracy: 0.001)
    }

    func testSaleDayTotalsSumCorrectly() {
        var day = SaleDay(name: "Test Day", date: Date())
        day.items = [
            SaleItem(name: "A", askingPrice: 10, soldPrice: 8, time: Date()),
            SaleItem(name: "B", askingPrice: 20, soldPrice: 20, time: Date())
        ]
        XCTAssertEqual(day.totalEarned, 28, accuracy: 0.001)
        XCTAssertEqual(day.totalAsked, 30, accuracy: 0.001)
        XCTAssertEqual(day.itemCount, 2)
    }

    func testToughestHaggleFindsLargestDiscountPercent() {
        var day = SaleDay(name: "Test Day", date: Date())
        day.items = [
            SaleItem(name: "A", askingPrice: 10, soldPrice: 8, time: Date()),
            SaleItem(name: "B", askingPrice: 20, soldPrice: 10, time: Date())
        ]
        XCTAssertEqual(day.toughestHaggle?.name, "B")
    }

    @MainActor
    func testStoreAddDayRespectsFreeLimit() {
        let store = FleafulStore()
        for day in store.saleDays { store.deleteDay(day.id) }
        XCTAssertTrue(store.addDay(name: "Day A", date: Date(), isPro: false))
        XCTAssertFalse(store.addDay(name: "Day B", date: Date(), isPro: false))
        XCTAssertTrue(store.addDay(name: "Day B", date: Date(), isPro: true))
    }

    @MainActor
    func testAddItemUpdatesDayTotal() {
        let store = FleafulStore()
        for day in store.saleDays { store.deleteDay(day.id) }
        store.addDay(name: "Day A", date: Date(), isPro: false)
        let dayID = store.saleDays[0].id
        store.addItem(toDay: dayID, name: "Lamp", askingPrice: 20, soldPrice: 15)
        XCTAssertEqual(store.saleDays[0].totalEarned, 15, accuracy: 0.001)
    }

    @MainActor
    func testDeleteItemRemovesFromDay() {
        let store = FleafulStore()
        for day in store.saleDays { store.deleteDay(day.id) }
        store.addDay(name: "Day A", date: Date(), isPro: false)
        let dayID = store.saleDays[0].id
        store.addItem(toDay: dayID, name: "Lamp", askingPrice: 20, soldPrice: 15)
        let itemID = store.saleDays[0].items[0].id
        store.deleteItem(itemID, fromDay: dayID)
        XCTAssertTrue(store.saleDays[0].items.isEmpty)
    }
}
