import SwiftUI

enum AppTheme {
    static let ink = Color(red: 0.03, green: 0.09, blue: 0.10)
    static let panel = Color(red: 0.06, green: 0.16, blue: 0.19).opacity(0.92)
    static let jade = Color(red: 0.24, green: 0.81, blue: 0.62)
    static let sand = Color(red: 0.91, green: 0.95, blue: 0.93)
    static let muted = Color(red: 0.62, green: 0.71, blue: 0.68)
    static let warn = Color(red: 0.91, green: 0.72, blue: 0.43)
    static let line = Color(red: 0.58, green: 0.82, blue: 0.74).opacity(0.22)
}

struct PanelModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding()
            .background(AppTheme.panel)
            .overlay(
                RoundedRectangle(cornerRadius: 18)
                    .stroke(AppTheme.line, lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 18))
    }
}

extension View {
    func panelStyle() -> some View {
        modifier(PanelModifier())
    }
}
