import SwiftUI

enum FleafulSheetMode: Identifiable {
    case addDay
    case addItem(UUID)
    case paywall

    var id: String {
        switch self {
        case .addDay: return "addDay"
        case .addItem(let dayID): return "addItem_\(dayID.uuidString)"
        case .paywall: return "paywall"
        }
    }
}

struct DayAddSheet: View {
    let onSave: (String, Date) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var name: String = ""
    @State private var date: Date = Date()

    var body: some View {
        NavigationStack {
            Form {
                Section("Sale Day") {
                    TextField("Name (e.g. Saturday Garage Sale)", text: $name)
                        .accessibilityIdentifier("dayNameField")
                    DatePicker("Date", selection: $date, displayedComponents: .date)
                        .accessibilityIdentifier("dayDatePicker")
                }
            }
            .navigationTitle("New Sale Day")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        onSave(name, date)
                        dismiss()
                    }
                    .accessibilityIdentifier("daySaveButton")
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
        .dismissKeyboardOnTap()
    }
}

/// The quirky "haggle slider" — user sets the asking price, then drags a
/// slider down from full price to the actual sold price, visually and
/// tactilely capturing the haggle rather than just typing two numbers.
struct ItemAddSheet: View {
    let onSave: (String, Double, Double) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var name: String = ""
    @State private var askingText: String = ""
    @State private var soldFraction: Double = 1.0

    private var askingPrice: Double {
        Double(askingText) ?? 0
    }

    private var soldPrice: Double {
        askingPrice * soldFraction
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Item") {
                    TextField("What did you sell?", text: $name)
                        .accessibilityIdentifier("itemNameField")
                    TextField("Asking price", text: $askingText)
                        .keyboardType(.decimalPad)
                        .accessibilityIdentifier("itemAskingField")
                }
                Section("Haggle Slider") {
                    Slider(value: $soldFraction, in: 0...1)
                        .accessibilityIdentifier("haggleSlider")
                    HStack {
                        Text("Sold for $\(String(format: "%.2f", soldPrice))")
                            .foregroundStyle(Theme.denim)
                        Spacer()
                        if askingPrice > 0 {
                            Text("\(Int((1 - soldFraction) * 100))% off asking")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("Log a Sale")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        onSave(name, askingPrice, soldPrice)
                        dismiss()
                    }
                    .accessibilityIdentifier("itemSaveButton")
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || askingPrice <= 0)
                }
            }
        }
        .dismissKeyboardOnTap()
    }
}
