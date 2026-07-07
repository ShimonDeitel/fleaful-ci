import SwiftUI

/// Main screen: a "market stall" ledger for the current sale day, with the
/// quirky Haggle Slider feature front and center — logging a sale means
/// dragging a slider from the asking price down to what you actually took,
/// which feels like the real haggling motion rather than typing two numbers.
struct SaleDayView: View {
    @EnvironmentObject private var store: FleafulStore
    @EnvironmentObject private var purchases: PurchaseManager
    @State private var sheetMode: FleafulSheetMode?

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.background.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 20) {
                        dayPicker

                        if let day = store.selectedDay {
                            summaryCard(day)

                            Button {
                                sheetMode = .addItem(day.id)
                            } label: {
                                Label("Log a Sale", systemImage: "tag.fill")
                                    .font(.headline)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Theme.terracotta)
                                    .foregroundStyle(.white)
                                    .clipShape(RoundedRectangle(cornerRadius: 16))
                            }
                            .buttonStyle(.plain)
                            .accessibilityIdentifier("logSaleButton")
                            .padding(.horizontal)

                            itemList(day)
                        } else {
                            emptyState
                        }
                    }
                    .padding(.bottom, 32)
                }
            }
            .navigationTitle("Fleaful")
            .dismissKeyboardOnTap()
            .sheet(item: $sheetMode) { mode in
                switch mode {
                case .paywall:
                    PaywallView().environmentObject(purchases)
                case .addDay:
                    DayAddSheet { name, date in
                        store.addDay(name: name, date: date, isPro: purchases.isPro)
                    }
                case .addItem(let dayID):
                    ItemAddSheet { name, asking, sold in
                        store.addItem(toDay: dayID, name: name, askingPrice: asking, soldPrice: sold)
                    }
                }
            }
        }
    }

    private var dayPicker: some View {
        HStack {
            Menu {
                ForEach(store.saleDays) { day in
                    Button(day.name) { store.selectedDayID = day.id }
                }
            } label: {
                HStack {
                    Text(store.selectedDay?.name ?? "No Sale Day")
                        .font(.headline)
                        .foregroundStyle(Theme.ink)
                    Image(systemName: "chevron.down")
                        .foregroundStyle(Theme.ink)
                }
            }
            .accessibilityIdentifier("dayPickerMenu")

            Spacer()

            Button {
                if store.canAddDay(isPro: purchases.isPro) {
                    sheetMode = .addDay
                } else {
                    sheetMode = .paywall
                }
            } label: {
                Image(systemName: "plus.circle")
                    .foregroundStyle(Theme.terracotta)
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("addDayButton")
        }
        .padding(.horizontal)
    }

    private func summaryCard(_ day: SaleDay) -> some View {
        VStack(spacing: 8) {
            Text("$\(String(format: "%.2f", day.totalEarned))")
                .font(Theme.numberFont)
                .foregroundStyle(Theme.terracottaDeep)
            Text("\(day.itemCount) item\(day.itemCount == 1 ? "" : "s") sold")
                .font(Theme.bodyFont)
                .foregroundStyle(.secondary)
            if let toughest = day.toughestHaggle, day.itemCount > 0 {
                Text("Toughest haggle: \(toughest.name) at \(Int(toughest.discountPercent * 100))% off")
                    .font(.caption)
                    .foregroundStyle(Theme.denim)
            }
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Theme.tagPaper)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .padding(.horizontal)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("summaryCard")
    }

    private func itemList(_ day: SaleDay) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            if !day.items.isEmpty {
                Text("Sold Today")
                    .font(.headline)
                    .foregroundStyle(Theme.ink)
                    .padding(.horizontal)

                ForEach(day.items) { item in
                    HStack {
                        VStack(alignment: .leading) {
                            Text(item.name).foregroundStyle(Theme.ink)
                            Text("Asked $\(String(format: "%.2f", item.askingPrice))")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Text("$\(String(format: "%.2f", item.soldPrice))")
                            .foregroundStyle(Theme.denim)
                            .font(.subheadline.bold())
                    }
                    .padding()
                    .background(Theme.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .padding(.horizontal)
                    .swipeActions(edge: .trailing) {
                        Button(role: .destructive) {
                            store.deleteItem(item.id, fromDay: day.id)
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                }
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "tag.fill")
                .font(.system(size: 48))
                .foregroundStyle(Theme.terracotta)
            Text("No sale day yet. Create one to start logging sales.")
                .foregroundStyle(.secondary)
        }
        .padding(.top, 60)
    }
}

#Preview {
    SaleDayView()
        .environmentObject(FleafulStore())
        .environmentObject(PurchaseManager())
}
