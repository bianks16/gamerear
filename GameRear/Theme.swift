//
//  Theme.swift
//  GameRear
//
//  Central design system: palette, gradients, spacing, typography.
//

import SwiftUI

// MARK: - Color from hex

extension Color {
    init(hex: String) {
        let s = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var rgb: UInt64 = 0
        Scanner(string: s).scanHexInt64(&rgb)
        let r, g, b, a: Double
        switch s.count {
        case 8: // RRGGBBAA
            r = Double((rgb & 0xFF000000) >> 24) / 255
            g = Double((rgb & 0x00FF0000) >> 16) / 255
            b = Double((rgb & 0x0000FF00) >> 8) / 255
            a = Double(rgb & 0x000000FF) / 255
        default: // RRGGBB
            r = Double((rgb & 0xFF0000) >> 16) / 255
            g = Double((rgb & 0x00FF00) >> 8) / 255
            b = Double(rgb & 0x0000FF) / 255
            a = 1
        }
        self.init(.sRGB, red: r, green: g, blue: b, opacity: a)
    }
}

// MARK: - Theme mode

enum ThemeMode: String, CaseIterable, Identifiable {
    case system, light, dark
    var id: String { rawValue }
    var label: String {
        switch self {
        case .system: return "System"
        case .light: return "Light"
        case .dark: return "Dark"
        }
    }
    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}

// MARK: - Palette

enum GR {
    // Backgrounds (dynamic light/dark so theme switch repaints)
    static let bg = dyn(light: "#FAF4E8", dark: "#1C1710")
    static let bgSecondary = dyn(light: "#F2E7D2", dark: "#241D14")
    static let bgDepth = dyn(light: "#E9DBC0", dark: "#2C2418")

    // Cards
    static let card = dyn(light: "#FFFFFF", dark: "#2A2318")
    static let cardHover = dyn(light: "#FAF4E8", dark: "#332A1D")
    static let border = dyn(light: "#E6D8BC", dark: "#4A3E29")
    static let divider = dyn(light: "#EEE1C8", dark: "#3A3122")

    // Brand
    static let primary = Color(hex: "#D99A36")     // warm amber
    static let primaryActive = Color(hex: "#BB7F1F")
    static let primaryGlow = Color(hex: "#F0BD60")
    static let forest = Color(hex: "#6E7A33")       // olive
    static let forestGlow = Color(hex: "#97A458")
    static let action = Color(hex: "#EE8A3A")       // orange
    static let actionGlow = Color(hex: "#F8AE66")

    // Status
    static let normal = Color(hex: "#5FA84A")       // green
    static let inProgress = Color(hex: "#D99A36")
    static let attention = Color(hex: "#F5B400")    // crowding / peck
    static let danger = Color(hex: "#E5484D")       // loss / disease / peck

    // Text (dynamic)
    static let textPrimary = dyn(light: "#3A2E12", dark: "#F3E9D4")
    static let textSecondary = dyn(light: "#6E5A2E", dark: "#C7B48C")
    static let textDisabled = dyn(light: "#A89464", dark: "#8A7C5A")

    // Button text tokens
    static let onPrimary = Color(hex: "#3A2806")
    static let onAction = Color(hex: "#3A1F08")
    static let onWood = Color(hex: "#FBFBEC")
    static let onDanger = Color(hex: "#FFFFFF")

    // Gradients
    static var amberGradient: LinearGradient {
        LinearGradient(colors: [primaryGlow, primary, primaryActive],
                       startPoint: .topLeading, endPoint: .bottomTrailing)
    }
    static var actionGradient: LinearGradient {
        LinearGradient(colors: [actionGlow, action],
                       startPoint: .topLeading, endPoint: .bottomTrailing)
    }
    static var forestGradient: LinearGradient {
        LinearGradient(colors: [forestGlow, forest],
                       startPoint: .topLeading, endPoint: .bottomTrailing)
    }
    static var bgGradient: LinearGradient {
        LinearGradient(colors: [GR.bg, GR.bgSecondary],
                       startPoint: .top, endPoint: .bottom)
    }

    // Effects
    static let amberGlow = Color(hex: "#D99A36").opacity(0.22)
    static let forestGlowShadow = Color(hex: "#6E7A33").opacity(0.20)
    static let softShadow = Color(hex: "#785A1E").opacity(0.10)

    // Dynamic color helper (light/dark pair)
    static func dyn(light: String, dark: String) -> Color {
        Color(UIColor { trait in
            trait.userInterfaceStyle == .dark ? UIColor(Color(hex: dark)) : UIColor(Color(hex: light))
        })
    }
}

// MARK: - Typography

extension Font {
    static func gr(_ size: CGFloat, _ weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .rounded)
    }
    static var grTitle: Font { .gr(26, .bold) }
    static var grHeadline: Font { .gr(19, .semibold) }
    static var grBody: Font { .gr(16, .regular) }
    static var grCaption: Font { .gr(13, .medium) }
    static var grNumber: Font { .gr(30, .bold) }
}

// MARK: - Spacing

enum Space {
    static let xs: CGFloat = 6
    static let s: CGFloat = 10
    static let m: CGFloat = 16
    static let l: CGFloat = 22
    static let xl: CGFloat = 30
}
