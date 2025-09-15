//
//  AssetColors.swift
//  Document Scanner
//
//  Created on 2025-01-09.
//

import SwiftUI

// MARK: - Comprehensive Asset Colors
// This file provides easy access to ALL colors defined in Assets.xcassets
// Centralized color management - change colors in Assets.xcassets, updates everywhere!

struct AssetColors {
    
    // MARK: - Background Colors
    static let backgroundPrimary = Color("BackgroundPrimary")
    static let backgroundSecondary = Color("BackgroundSecondary")
    static let backgroundTertiary = Color("BackgroundTertiary")
    
    // MARK: - Text Colors
    static let textPrimary = Color("TextPrimary")
    static let textSecondary = Color("TextSecondary")
    static let textTertiary = Color("TextTertiary")
    
    // MARK: - Primary Brand Colors
    static let primaryPurple = Color("PrimaryPurple")
    static let secondaryPurple = Color("SecondaryPurple")
    
    // MARK: - Accent Colors
    static let accentBlue = Color("AccentBlue")
    static let accentOrange = Color("AccentOrange")
    static let accentPink = Color("AccentPink")
    static let accentGreen = Color("AccentGreen")
    static let accentRed = Color("AccentRed")
    
    // MARK: - Shadow Colors
    static let shadowColor = Color("ShadowColor")
    
    // MARK: - System Colors (for special cases)
    static let black = Color.black
    static let white = Color.white
    static let clear = Color.clear
    
    // MARK: - Navigation Colors
    static var navigationBackground: Color {
        Color(UIColor.systemBackground)
    }
    
    static let navigationTint = primaryPurple
    
    static var navigationTitle: Color {
        Color(UIColor.label)
    }
    
    // MARK: - Card Colors
    static var cardBackground: Color {
        Color(UIColor.secondarySystemBackground)
    }
    
    static var cardBorder: Color {
        Color(UIColor.separator)
    }
    
    // MARK: - Glass Effect Colors
    static let glassBackground = Color.white.opacity(0.25)
    static let glassBorder = Color.white.opacity(0.18)
    static let glassBlur = Color.white.opacity(0.1)
    
    // MARK: - Shadow Variations
    static let shadowPrimary = Color.black.opacity(0.08)
    static let shadowSecondary = primaryPurple.opacity(0.15)
}

// MARK: - Convenience Extensions
extension Color {
    // Quick access to asset colors
    static let asset = AssetColors.self
}

// MARK: - Legacy Support & ThemeManager Integration
// This maintains compatibility with existing Constants.Colors usage
extension Constants {
    struct Colors {
        // Background Colors
        static let backgroundStart = AssetColors.backgroundPrimary
        static let backgroundSecondary = AssetColors.backgroundSecondary
        static let backgroundTertiary = AssetColors.backgroundTertiary
        
        // Text Colors
        static let textPrimary = AssetColors.textPrimary
        static let textSecondary = AssetColors.textSecondary
        static let textTertiary = AssetColors.textTertiary
        
        // Accent Colors
        static let primaryPurple = AssetColors.primaryPurple
        static let secondaryPurple = AssetColors.secondaryPurple
        static let accentBlue = AssetColors.accentBlue
        static let accentOrange = AssetColors.accentOrange
        static let accentPink = AssetColors.accentPink
        
        // Navigation Colors
        static var navigationBackground: Color {
            AssetColors.navigationBackground
        }
        
        static let navigationTint = AssetColors.navigationTint
        
        static var navigationTitle: Color {
            AssetColors.navigationTitle
        }
        
        // Card Colors
        static var cardBackground: Color {
            AssetColors.cardBackground
        }
        
        static var cardBorder: Color {
            AssetColors.cardBorder
        }
        
        // Legacy Colors (for backward compatibility)
        static var backgroundEnd: Color {
            Color(UIColor.tertiarySystemBackground)
        }
        
        static let glassBackground = AssetColors.glassBackground
        static let glassBorder = AssetColors.glassBorder
        static let glassBlur = AssetColors.glassBlur
        static let shadowPrimary = AssetColors.shadowPrimary
        static let shadowSecondary = AssetColors.shadowSecondary
        static let shadowColor = AssetColors.shadowColor
    }
}

// MARK: - ThemeManager Color Integration
// This replaces all the hardcoded colors in ThemeManager
extension AppColors {
    // Primary Colors
    static let primaryPurple = AssetColors.primaryPurple
    static let secondaryPurple = AssetColors.secondaryPurple
    
    // Accent Colors
    static let accentBlue = AssetColors.accentBlue
    static let accentOrange = AssetColors.accentOrange
    static let accentPink = AssetColors.accentPink
    static let accentGreen = AssetColors.accentGreen
    static let accentRed = AssetColors.accentRed
    
    // Theme-aware colors (now using Asset colors)
    static func backgroundColor(isDarkMode: Bool) -> Color {
        return AssetColors.backgroundPrimary
    }
    
    static func secondaryBackground(isDarkMode: Bool) -> Color {
        return AssetColors.backgroundSecondary
    }
    
    static func textPrimary(isDarkMode: Bool) -> Color {
        return AssetColors.textPrimary
    }
    
    static func textSecondary(isDarkMode: Bool) -> Color {
        return AssetColors.textSecondary
    }
}

// MARK: - Legacy AppColors Extensions
// These provide backward compatibility for any code that might reference the old nested structs
extension AppColors {
    struct Background {
        static var primary: Color { AssetColors.backgroundPrimary }
        static var secondary: Color { AssetColors.backgroundSecondary }
        static var tertiary: Color { AssetColors.backgroundTertiary }
    }
    
    struct Text {
        static var primary: Color { AssetColors.textPrimary }
        static var secondary: Color { AssetColors.textSecondary }
        static var tertiary: Color { AssetColors.textTertiary }
    }
    
    struct Navigation {
        static var background: Color { AssetColors.navigationBackground }
        static var tint: Color { AssetColors.navigationTint }
        static var title: Color { AssetColors.navigationTitle }
    }
    
    struct Card {
        static var background: Color { AssetColors.cardBackground }
        static var border: Color { AssetColors.cardBorder }
    }
    
    struct Shadow {
        static var color: Color { AssetColors.shadowColor }
    }
}
