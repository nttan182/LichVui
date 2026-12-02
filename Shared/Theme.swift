import SwiftUI
import UIKit

// MARK: - Bảng màu vui tươi (tự đổi theo chế độ Sáng/Tối)

enum Theme {
    static let background = Color(light: 0xFFF8F0, dark: 0x1C1A24)   // kem nhạt
    static let card       = Color(light: 0xFFFFFF, dark: 0x2A2733)
    static let ink        = Color(light: 0x2E2A3B, dark: 0xF4F1FA)   // chữ chính
    static let subtle     = Color(light: 0x8A8598, dark: 0xA9A4B8)   // chữ phụ
    static let accent     = Color(hex: 0xFF6B6B)
    static let accentGradient = LinearGradient(
        colors: [Color(hex: 0xFF6B6B), Color(hex: 0xFF9F7A)],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
}

/// Màu gắn cho từng lịch
enum EventColor: String, Codable, CaseIterable, Identifiable {
    case coral, sun, mint, sky, lavender, pink

    var id: String { rawValue }

    private var hexes: (UInt32, UInt32) {
        switch self {
        case .coral:    (0xFF6B6B, 0xFF9F7A)
        case .sun:      (0xFFB938, 0xFFD966)
        case .mint:     (0x22B89A, 0x5FD9BB)
        case .sky:      (0x4DA3FF, 0x7CC4FF)
        case .lavender: (0x8C6BFF, 0xB79CFF)
        case .pink:     (0xFF6FB1, 0xFF9CCB)
        }
    }

    var color: Color { Color(hex: hexes.0) }
    var soft: Color { color.opacity(0.18) }
    var gradient: LinearGradient {
        LinearGradient(colors: [Color(hex: hexes.0), Color(hex: hexes.1)],
                       startPoint: .topLeading, endPoint: .bottomTrailing)
    }
    /// Màu chữ đặt trên nền màu này (vàng thì dùng chữ đậm cho dễ đọc)
    var onColor: Color { self == .sun ? Color(hex: 0x3A2E12) : .white }
}

// MARK: - Helpers

extension UIColor {
    convenience init(hex: UInt32, alpha: CGFloat = 1) {
        self.init(red: CGFloat((hex >> 16) & 0xFF) / 255,
                  green: CGFloat((hex >> 8) & 0xFF) / 255,
                  blue: CGFloat(hex & 0xFF) / 255,
                  alpha: alpha)
    }
}

extension Color {
    init(hex: UInt32) { self.init(uiColor: UIColor(hex: hex)) }

    init(light: UInt32, dark: UInt32) {
        self.init(uiColor: UIColor { trait in
            trait.userInterfaceStyle == .dark ? UIColor(hex: dark) : UIColor(hex: light)
        })
    }
}
