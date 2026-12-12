import SwiftUI
import UIKit

extension Color {
    init(hex: UInt, alpha: Double = 1.0) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255.0,
            green: Double((hex >> 8) & 0xFF) / 255.0,
            blue: Double(hex & 0xFF) / 255.0,
            opacity: alpha
        )
    }
}

enum AppearanceMode: String, CaseIterable, Identifiable, Codable, Sendable {
    case system
    case light
    case dark

    var id: String { rawValue }

    var title: String {
        switch self {
        case .system: return "Авто"
        case .light: return "Светлая"
        case .dark: return "Тёмная"
        }
    }

    var icon: String {
        switch self {
        case .system: return "circle.lefthalf.filled"
        case .light: return "sun.max.fill"
        case .dark: return "moon.stars.fill"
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

enum AppThemeID: String, CaseIterable, Identifiable, Codable, Sendable {
    case coverClassic
    case emeraldMosque
    case sepiaManuscript
    case sapphireGold
    case terracottaRose

    var id: String { rawValue }

    var palette: ThemePalette {
        switch self {
        case .coverClassic:
            return ThemePalette(
                id: self,
                name: "Обложка Тасрифа",
                subtitle: "Бирюза, пергамент и абрикос книги",
                accent: Color(hex: 0x2D9389),
                secondary: Color(hex: 0xD97F43),
                tertiary: Color(hex: 0x6C76A8),
                lightBG: Color(hex: 0xF3EFE7),
                lightCard: Color(hex: 0xFCFBF8),
                darkBG: Color(hex: 0x131619),
                darkCard: Color(hex: 0x1C2126)
            )
        case .emeraldMosque:
            return ThemePalette(
                id: self,
                name: "Изумруд Мечети",
                subtitle: "Глубокий изумруд и тёплое золото",
                accent: Color(hex: 0x1E8262),
                secondary: Color(hex: 0xC99838),
                tertiary: Color(hex: 0x3D6E70),
                lightBG: Color(hex: 0xEFF5F2),
                lightCard: Color(hex: 0xFAFCFB),
                darkBG: Color(hex: 0x0E1613),
                darkCard: Color(hex: 0x17241F)
            )
        case .sepiaManuscript:
            return ThemePalette(
                id: self,
                name: "Манускрипт",
                subtitle: "Уютная бумага и чернила калама",
                accent: Color(hex: 0x94572A),
                secondary: Color(hex: 0x5E7549),
                tertiary: Color(hex: 0xB5844A),
                lightBG: Color(hex: 0xF6EFE1),
                lightCard: Color(hex: 0xFDF9F0),
                darkBG: Color(hex: 0x1A1511),
                darkCard: Color(hex: 0x261F1A)
            )
        case .sapphireGold:
            return ThemePalette(
                id: self,
                name: "Сапфир и Золото",
                subtitle: "Андалусский синий и янтарь",
                accent: Color(hex: 0x2B5FA3),
                secondary: Color(hex: 0xD69D36),
                tertiary: Color(hex: 0x5F76B8),
                lightBG: Color(hex: 0xF0F4FA),
                lightCard: Color(hex: 0xFAFBFD),
                darkBG: Color(hex: 0x0F141E),
                darkCard: Color(hex: 0x182131)
            )
        case .terracottaRose:
            return ThemePalette(
                id: self,
                name: "Коралл Заката",
                subtitle: "Пыльная роза, терракота и мята",
                accent: Color(hex: 0xBA5A61),
                secondary: Color(hex: 0x3C9189),
                tertiary: Color(hex: 0xD98B5F),
                lightBG: Color(hex: 0xF9F2F1),
                lightCard: Color(hex: 0xFDFBFB),
                darkBG: Color(hex: 0x1A1214),
                darkCard: Color(hex: 0x271B1E)
            )
        }
    }
}

struct ThemePalette: Sendable {
    let id: AppThemeID
    let name: String
    let subtitle: String
    let accent: Color
    let secondary: Color
    let tertiary: Color
    let lightBG: Color
    let lightCard: Color
    let darkBG: Color
    let darkCard: Color

    var success: Color { Color(hex: 0x2F9E67) }
    var warning: Color { Color(hex: 0xE09438) }
    var danger: Color { Color(hex: 0xD64E54) }

    func background(for scheme: ColorScheme) -> Color {
        scheme == .dark ? darkBG : lightBG
    }

    func card(for scheme: ColorScheme) -> Color {
        scheme == .dark ? darkCard : lightCard
    }

    func border(for scheme: ColorScheme) -> Color {
        scheme == .dark ? Color.white.opacity(0.09) : Color.black.opacity(0.07)
    }
}

/// Geometric lattice background mirroring the book cover pattern
struct GeometricLatticeBackground: View {
    let palette: ThemePalette
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        ZStack {
            palette.background(for: scheme)
            Canvas { context, size in
                let step: CGFloat = 54
                var path = Path()
                var x: CGFloat = -size.height
                while x < size.width + size.height {
                    path.move(to: CGPoint(x: x, y: 0))
                    path.addLine(to: CGPoint(x: x + size.height, y: size.height))
                    path.move(to: CGPoint(x: x + size.height, y: 0))
                    path.addLine(to: CGPoint(x: x, y: size.height))
                    x += step
                }
                let opacity = scheme == .dark ? 0.045 : 0.055
                context.stroke(path, with: .color(palette.accent.opacity(opacity)), lineWidth: 0.8)
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }
}

/// Moroccan quatrefoil silhouette from the cover of Tasrif
struct QuatrefoilShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let cx = rect.midX
        let cy = rect.midY
        let r = min(rect.width, rect.height) * 0.31
        let d = min(rect.width, rect.height) * 0.19
        let centers = [
            CGPoint(x: cx, y: cy - d),
            CGPoint(x: cx, y: cy + d),
            CGPoint(x: cx - d, y: cy),
            CGPoint(x: cx + d, y: cy)
        ]
        for c in centers {
            p.addEllipse(in: CGRect(x: c.x - r, y: c.y - r, width: r * 2, height: r * 2))
        }
        return p
    }
}

/// Native iOS 26/27 Liquid Glass with clean fallback for iOS 18–25
struct AdaptiveGlassModifier<S: Shape>: ViewModifier {
    let shape: S
    let interactive: Bool

    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            if interactive {
                content.glassEffect(.regular.interactive(), in: shape)
            } else {
                content.glassEffect(.regular, in: shape)
            }
        } else {
            content
                .background(.ultraThinMaterial, in: shape)
                .overlay(shape.stroke(Color.primary.opacity(0.08), lineWidth: 1))
        }
    }
}

extension View {
    func adaptiveGlass<S: Shape>(in shape: S, interactive: Bool = false) -> some View {
        modifier(AdaptiveGlassModifier(shape: shape, interactive: interactive))
    }
}

@MainActor
enum Haptics {
    static func tap(_ enabled: Bool) {
        guard enabled else { return }
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    static func medium(_ enabled: Bool) {
        guard enabled else { return }
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }

    static func success(_ enabled: Bool) {
        guard enabled else { return }
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }

    static func error(_ enabled: Bool) {
        guard enabled else { return }
        UINotificationFeedbackGenerator().notificationOccurred(.error)
    }
}
