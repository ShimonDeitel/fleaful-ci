import Foundation

@MainActor
final class FleafulStore: ObservableObject {
    @Published private(set) var saleDays: [SaleDay] = []
    @Published var selectedDayID: UUID?

    static let freeDayLimit = 1

    private let fileURL: URL

    init() {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        self.fileURL = dir.appendingPathComponent("fleaful_days.json")
        if ProcessInfo.processInfo.arguments.contains("-uiTestReset") {
            try? FileManager.default.removeItem(at: fileURL)
        }
        load()
        if saleDays.isEmpty {
            seedDefault()
        }
        selectedDayID = saleDays.first?.id
    }

    private func seedDefault() {
        saleDays = [SaleDay(name: "Saturday Garage Sale", date: Date())]
        save()
    }

    var selectedDay: SaleDay? {
        saleDays.first { $0.id == selectedDayID }
    }

    func canAddDay(isPro: Bool) -> Bool {
        isPro || saleDays.count < Self.freeDayLimit
    }

    @discardableResult
    func addDay(name: String, date: Date, isPro: Bool) -> Bool {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, canAddDay(isPro: isPro) else { return false }
        let day = SaleDay(name: trimmed, date: date)
        saleDays.append(day)
        if selectedDayID == nil { selectedDayID = day.id }
        save()
        return true
    }

    func deleteDay(_ id: UUID) {
        saleDays.removeAll { $0.id == id }
        if selectedDayID == id { selectedDayID = saleDays.first?.id }
        save()
    }

    @discardableResult
    func addItem(toDay dayID: UUID, name: String, askingPrice: Double, soldPrice: Double) -> Bool {
        guard let idx = saleDays.firstIndex(where: { $0.id == dayID }) else { return false }
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, askingPrice > 0, soldPrice >= 0 else { return false }
        let item = SaleItem(name: trimmed, askingPrice: askingPrice, soldPrice: soldPrice, time: Date())
        saleDays[idx].items.insert(item, at: 0)
        save()
        return true
    }

    func deleteItem(_ itemID: UUID, fromDay dayID: UUID) {
        guard let idx = saleDays.firstIndex(where: { $0.id == dayID }) else { return }
        saleDays[idx].items.removeAll { $0.id == itemID }
        save()
    }

    func deleteAllData() {
        saleDays = []
        seedDefault()
        selectedDayID = saleDays.first?.id
    }

    // MARK: - Persistence

    private struct Snapshot: Codable {
        var saleDays: [SaleDay]
    }

    private func load() {
        guard let data = try? Data(contentsOf: fileURL) else { return }
        if let decoded = try? JSONDecoder().decode(Snapshot.self, from: data) {
            saleDays = decoded.saleDays
        }
    }

    private func save() {
        let snapshot = Snapshot(saleDays: saleDays)
        guard let data = try? JSONEncoder().encode(snapshot) else { return }
        try? data.write(to: fileURL, options: .atomic)
    }
}
