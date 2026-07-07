import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var store: FleafulStore
    @EnvironmentObject private var purchases: PurchaseManager
    @AppStorage("fleaful_haptics_enabled") private var hapticsEnabled: Bool = true
    @AppStorage("fleaful_default_currency_symbol") private var currencySymbol: String = "$"

    @State private var showingDeleteConfirm = false
    @State private var sheetMode: FleafulSheetMode?

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    if purchases.isPro {
                        HStack {
                            Image(systemName: "checkmark.seal.fill").foregroundStyle(Theme.terracotta)
                            Text("Fleaful Pro active")
                        }
                    } else {
                        Button {
                            sheetMode = .paywall
                        } label: {
                            HStack {
                                Image(systemName: "star.fill").foregroundStyle(Theme.terracotta)
                                Text("Unlock Fleaful Pro")
                                Spacer()
                                Image(systemName: "chevron.right").foregroundStyle(.secondary)
                            }
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("settingsUnlockProButton")
                    }
                }

                Section("Sale Days") {
                    Text("\(store.saleDays.count) day\(store.saleDays.count == 1 ? "" : "s") \(purchases.isPro ? "" : "(free: \(FleafulStore.freeDayLimit))")")
                        .foregroundStyle(.secondary)
                }

                Section("Preferences") {
                    Toggle(isOn: $hapticsEnabled) {
                        Label("Haptics", systemImage: "hand.tap.fill")
                    }
                    .tint(Theme.terracotta)

                    Picker("Currency symbol", selection: $currencySymbol) {
                        Text("$").tag("$")
                        Text("\u{20AC}").tag("\u{20AC}")
                        Text("\u{00A3}").tag("\u{00A3}")
                    }
                    .accessibilityIdentifier("currencyPicker")

                    Button {
                        Task { await purchases.restore() }
                    } label: {
                        Label("Restore Purchases", systemImage: "arrow.clockwise")
                    }
                    .buttonStyle(.plain)
                }

                Section("About") {
                    Link(destination: URL(string: "https://shimondeitel.github.io/fleaful-site/privacy.html")!) {
                        Label("Privacy Policy", systemImage: "hand.raised.fill")
                    }
                    Link(destination: URL(string: "https://shimondeitel.github.io/fleaful-site/terms.html")!) {
                        Label("Terms of Use", systemImage: "doc.text.fill")
                    }
                    Link(destination: URL(string: "mailto:s0533495227@gmail.com")!) {
                        Label("Contact Support", systemImage: "envelope.fill")
                    }
                    HStack {
                        Text("Version")
                        Spacer()
                        Text(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")
                            .foregroundStyle(.secondary)
                    }
                }

                Section {
                    Button(role: .destructive) {
                        showingDeleteConfirm = true
                    } label: {
                        Label("Delete All Data", systemImage: "trash.fill")
                    }
                    .buttonStyle(.plain)
                }
            }
            .navigationTitle("Settings")
            .sheet(item: $sheetMode) { mode in
                if case .paywall = mode {
                    PaywallView().environmentObject(purchases)
                }
            }
            .alert("Delete All Data?", isPresented: $showingDeleteConfirm) {
                Button("Cancel", role: .cancel) {}
                Button("Delete Everything", role: .destructive) {
                    store.deleteAllData()
                }
            } message: {
                Text("This permanently removes every sale day and item. This cannot be undone.")
            }
        }
        .dismissKeyboardOnTap()
    }
}

#Preview {
    SettingsView()
        .environmentObject(FleafulStore())
        .environmentObject(PurchaseManager())
}
