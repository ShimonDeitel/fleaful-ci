import SwiftUI

struct RootTabView: View {
    var body: some View {
        TabView {
            SaleDayView()
                .tabItem {
                    Label("Home", systemImage: "tag.fill")
                }

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
        }
        .tint(Theme.terracotta)
    }
}

#Preview {
    RootTabView()
        .environmentObject(FleafulStore())
        .environmentObject(PurchaseManager())
}
