import SwiftUI

@main
struct FleafulApp: App {
    @StateObject private var store = FleafulStore()
    @StateObject private var purchases = PurchaseManager()

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environmentObject(store)
                .environmentObject(purchases)
        }
    }
}
