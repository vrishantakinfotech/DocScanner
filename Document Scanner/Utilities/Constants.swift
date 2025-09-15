//
//  Constants.swift
//  Document Scanner
//
//  Created by Jigar on 30/08/25.
//

import SwiftUI

struct Constants {
    
    
    // MARK: - Fonts
    struct Fonts {
        static let largeTitle = Font.system(size: 32, weight: .bold, design: .default)
        static let title = Font.system(size: 24, weight: .semibold, design: .default)
        static let headline = Font.system(size: 18, weight: .medium, design: .default)
        static let body = Font.system(size: 16, weight: .regular, design: .default)
        static let caption = Font.system(size: 14, weight: .regular, design: .default)
        static let button = Font.system(size: 16, weight: .semibold, design: .default)
    }
    
    // MARK: - Spacing
    struct Spacing {
        static let extraSmall: CGFloat = 4
        static let small: CGFloat = 8
        static let medium: CGFloat = 16
        static let large: CGFloat = 24
        static let extraLarge: CGFloat = 32
        static let huge: CGFloat = 48
    }
    
    // MARK: - Corner Radius
    struct CornerRadius {
        static let small: CGFloat = 8
        static let medium: CGFloat = 12
        static let large: CGFloat = 16
        static let extraLarge: CGFloat = 24
    }
    
    // MARK: - Animation
    struct Animation {
        static let defaultDuration: Double = 0.4
        static let slowDuration: Double = 0.7
        static let fastDuration: Double = 0.2
        static let bouncy = SwiftUI.Animation.spring(response: 0.6, dampingFraction: 0.7, blendDuration: 0.3)
        static let smooth = SwiftUI.Animation.easeInOut(duration: defaultDuration)
        static let snappy = SwiftUI.Animation.interpolatingSpring(stiffness: 300, damping: 30)
        static let gentle = SwiftUI.Animation.easeOut(duration: slowDuration)
    }
    
    // MARK: - Onboarding
    struct Onboarding {
        static let pageIndicatorHeight: CGFloat = 8
        static let pageIndicatorWidth: CGFloat = 24
        static let buttonHeight: CGFloat = 56
        static let iconSize: CGFloat = 120
        static let cardSize: CGFloat = 280
        static let maxContentWidth: CGFloat = 320
        static let glassBlurRadius: CGFloat = 20
    }
    
    // MARK: - Effects
    struct Effects {
        static let cardShadowRadius: CGFloat = 20
        static let cardShadowY: CGFloat = 8
        static let glassCornerRadius: CGFloat = 28
        static let buttonCornerRadius: CGFloat = 16
        static let iconCornerRadius: CGFloat = 24
    }
    
    // MARK: - System Images
    struct SystemImages {
        static let documentScan = "doc.text.viewfinder"
        static let camera = "camera.fill"
        static let folder = "folder.fill"
        static let checkmark = "checkmark.circle.fill"
        static let chevronRight = "chevron.right"
        static let xmark = "xmark"
    }
}
