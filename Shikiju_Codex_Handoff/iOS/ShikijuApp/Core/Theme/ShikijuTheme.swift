import SwiftUI

enum ShikijuTheme {
    static let primary = Color(red: 0.08, green: 0.43, blue: 0.32)
    static let secondary = Color(red: 0.20, green: 0.62, blue: 0.55)
    static let background = Color(red: 0.97, green: 0.98, blue: 0.95)
    static let card = Color.white
}

struct ShikijuCard: ViewModifier {
    func body(content: Content) -> some View {
        content.padding(16).background(ShikijuTheme.card)
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .shadow(color: .black.opacity(0.06), radius: 10, y: 4)
    }
}

extension View {
    func shikijuCard() -> some View { modifier(ShikijuCard()) }
}
