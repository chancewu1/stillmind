import SwiftUI

struct Theme {

    // MARK: - Colors

    static let deepGreen = Color(hex: "1A2A1A")
    static let deepGray = Color(hex: "1C1C1E")
    static let gold = Color(hex: "C9A84C")
    static let softWhite = Color.white.opacity(0.95)
    static let mutedWhite = Color.white.opacity(0.7)
    static let subtleWhite = Color.white.opacity(0.5)
    static let faintWhite = Color.white.opacity(0.3)

    static var backgroundColor: Color {
        let hour = Calendar.current.component(.hour, from: Date())
        return hour >= 20 ? Color(hex: "0F0F0F") : deepGreen
    }

    static var isNightMode: Bool {
        Calendar.current.component(.hour, from: Date()) >= 20
    }

    // MARK: - Typography

    static func title(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 28, weight: .light, design: .serif))
            .foregroundColor(softWhite)
            .tracking(2)
    }

    static func headline(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 20, weight: .regular, design: .serif))
            .foregroundColor(softWhite)
            .tracking(1)
    }

    static func body(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 16, weight: .light, design: .default))
            .foregroundColor(mutedWhite)
            .lineSpacing(6)
    }

    static func caption(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 13, weight: .light, design: .default))
            .foregroundColor(subtleWhite)
    }

    static func quote(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 18, weight: .light, design: .serif))
            .foregroundColor(gold)
            .italic()
            .multilineTextAlignment(.center)
            .lineSpacing(8)
    }

    // MARK: - Common Modifiers

    static var cardBackground: some View {
        RoundedRectangle(cornerRadius: 16)
            .fill(Color.white.opacity(0.05))
    }

    static var goldBorder: some View {
        RoundedRectangle(cornerRadius: 16)
            .stroke(gold.opacity(0.3), lineWidth: 1)
    }
}

// MARK: - Color Extension

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - View Modifiers

struct CardStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.white.opacity(0.05))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Theme.gold.opacity(0.3), lineWidth: 1)
            )
    }
}

extension View {
    func cardStyle() -> some View {
        modifier(CardStyle())
    }
}
