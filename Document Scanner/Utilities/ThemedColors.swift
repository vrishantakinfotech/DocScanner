//
//  ThemedColors.swift
//  Document Scanner
//
//  Created by Jigar on 30/08/25.
//

import SwiftUI

// MARK: - Themed Colors
struct ThemedColors {
    @ObservedObject var themeManager: ThemeManager
    
    init(_ themeManager: ThemeManager) {
        self.themeManager = themeManager
    }
    
    // MARK: - Background Colors
    var backgroundPrimary: Color {
        switch themeManager.currentTheme {
        case .light:
            return Color(red: 0.98, green: 0.98, blue: 0.98) // Light background
        case .dark:
            return Color(red: 0.11, green: 0.11, blue: 0.12) // Dark background
        case .system:
            return Color(UIColor.systemBackground)
        }
    }
    
    var backgroundSecondary: Color {
        switch themeManager.currentTheme {
        case .light:
            return Color.white
        case .dark:
            return Color(red: 0.17, green: 0.17, blue: 0.18) // Dark secondary
        case .system:
            return Color(UIColor.secondarySystemBackground)
        }
    }
    
    var backgroundTertiary: Color {
        switch themeManager.currentTheme {
        case .light:
            return Color(red: 0.96, green: 0.97, blue: 0.99) // Light tertiary
        case .dark:
            return Color(red: 0.22, green: 0.22, blue: 0.24) // Dark tertiary
        case .system:
            return Color(UIColor.tertiarySystemBackground)
        }
    }
    
    // MARK: - Text Colors
    var textPrimary: Color {
        switch themeManager.currentTheme {
        case .light:
            return Color.black
        case .dark:
            return Color.white
        case .system:
            return Color(UIColor.label)
        }
    }
    
    var textSecondary: Color {
        switch themeManager.currentTheme {
        case .light:
            return Color(red: 0.44, green: 0.44, blue: 0.46)
        case .dark:
            return Color(red: 0.92, green: 0.92, blue: 0.96)
        case .system:
            return Color(UIColor.secondaryLabel)
        }
    }
    
    var textTertiary: Color {
        switch themeManager.currentTheme {
        case .light:
            return Color(red: 0.68, green: 0.68, blue: 0.70)
        case .dark:
            return Color(red: 0.76, green: 0.76, blue: 0.80)
        case .system:
            return Color(UIColor.tertiaryLabel)
        }
    }
    
    // MARK: - Card Colors
    var cardBackground: Color {
        return backgroundSecondary
    }
    
    var cardBorder: Color {
        switch themeManager.currentTheme {
        case .light:
            return Color.black.opacity(0.1)
        case .dark:
            return Color.white.opacity(0.1)
        case .system:
            return Color(UIColor.separator)
        }
    }
    
    // MARK: - Shadow Colors
    var shadowColor: Color {
        switch themeManager.currentTheme {
        case .light:
            return Color.black.opacity(0.1)
        case .dark:
            return Color.clear // No shadow in dark mode
        case .system:
            return themeManager.isDarkMode ? Color.clear : Color.black.opacity(0.1)
        }
    }
}

// MARK: - Environment Key
struct ThemeManagerKey: EnvironmentKey {
    static let defaultValue = ThemeManager()
}

extension EnvironmentValues {
    var themeManager: ThemeManager {
        get { self[ThemeManagerKey.self] }
        set { self[ThemeManagerKey.self] = newValue }
    }
}

// MARK: - View Extension
extension View {
    func themedColors() -> ThemedColors {
        return ThemedColors(ThemeManagerKey.defaultValue)
    }
}

// MARK: - Themed Color Modifier
struct ThemedColorModifier: ViewModifier {
    @ObservedObject var themeManager: ThemeManager
    
    func body(content: Content) -> some View {
        content
            .environment(\.themeManager, themeManager)
            .preferredColorScheme(themeManager.currentTheme.colorScheme)
    }
}

extension View {
    func withThemedColors(themeManager: ThemeManager) -> some View {
        self.modifier(ThemedColorModifier(themeManager: themeManager))
    }
}
