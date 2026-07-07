import SwiftUI

/// Fleaful palette: sun-bleached terracotta stall + denim-blue price tags.
/// Distinct from every prior app (no mint/copper, no slate/gold, no cream/ink).
enum Theme {
    static let terracotta = Color(red: 0.78, green: 0.42, blue: 0.29)
    static let terracottaDeep = Color(red: 0.58, green: 0.28, blue: 0.18)
    static let denim = Color(red: 0.27, green: 0.40, blue: 0.55)
    static let denimBright = Color(red: 0.38, green: 0.54, blue: 0.72)
    static let tagPaper = Color(red: 0.98, green: 0.94, blue: 0.87)
    static let ink = Color(red: 0.20, green: 0.16, blue: 0.13)
    static let background = Color(red: 0.98, green: 0.96, blue: 0.92)
    static let cardBackground = Color.white

    static let titleFont = Font.system(size: 28, weight: .bold, design: .rounded)
    static let bodyFont = Font.system(size: 17, weight: .regular, design: .rounded)
    static let numberFont = Font.system(size: 40, weight: .heavy, design: .rounded)
}

extension View {
    func dismissKeyboardOnTap() -> some View {
        simultaneousGesture(TapGesture().onEnded {
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        })
    }
}
