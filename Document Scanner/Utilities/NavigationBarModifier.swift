//
//  NavigationBarModifier.swift
//  Document Scanner
//
//  Created by Jigar on 30/08/25.
//

import SwiftUI

// MARK: - Navigation Bar Appearance Modifier
struct NavigationBarAppearanceModifier: ViewModifier {
    let backgroundColor: Color
    let titleColor: Color
    let tintColor: Color
    
    init(
        backgroundColor: Color = AppColors.Navigation.background,
        titleColor: Color = AppColors.Navigation.title,
        tintColor: Color = AppColors.Navigation.tint
    ) {
        self.backgroundColor = backgroundColor
        self.titleColor = titleColor
        self.tintColor = tintColor
    }
    
    func body(content: Content) -> some View {
        content
            .onAppear {
                configureNavigationBar()
            }
            .accentColor(tintColor)
    }
    
    private func configureNavigationBar() {
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(backgroundColor)
        appearance.titleTextAttributes = [.foregroundColor: UIColor(titleColor)]
        appearance.largeTitleTextAttributes = [.foregroundColor: UIColor(titleColor)]
        
        // Remove shadow in dark mode, keep in light mode
        appearance.shadowColor = UIColor { traitCollection in
            traitCollection.userInterfaceStyle == .dark ? UIColor.clear : UIColor.black.withAlphaComponent(0.1)
        }
        
        UINavigationBar.appearance().standardAppearance = appearance
        UINavigationBar.appearance().compactAppearance = appearance
        UINavigationBar.appearance().scrollEdgeAppearance = appearance
        UINavigationBar.appearance().tintColor = UIColor(tintColor)
    }
}

// MARK: - Custom Navigation Button Style
struct ThemedNavigationButtonStyle: ButtonStyle {
    let color: Color
    
    init(color: Color = AppColors.Navigation.tint) {
        self.color = color
    }
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundColor(color)
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

// MARK: - View Extensions
extension View {
    func themedNavigationBar(
        backgroundColor: Color = AppColors.Navigation.background,
        titleColor: Color = AppColors.Navigation.title,
        tintColor: Color = AppColors.Navigation.tint
    ) -> some View {
        self.modifier(NavigationBarAppearanceModifier(
            backgroundColor: backgroundColor,
            titleColor: titleColor,
            tintColor: tintColor
        ))
    }
    
    func themedNavigationButton() -> some View {
        self.buttonStyle(ThemedNavigationButtonStyle())
    }
}

// MARK: - Custom Navigation Bar Items
struct ThemedNavigationBarItems {
    
    // Cancel Button
    static func cancelButton(action: @escaping () -> Void) -> some View {
        Button("Cancel", action: action)
            .themedNavigationButton()
    }
    
    // Done Button
    static func doneButton(action: @escaping () -> Void) -> some View {
        Button("Done", action: action)
            .font(.system(size: 16, weight: .semibold))
            .themedNavigationButton()
    }
    
    // Save Button
    static func saveButton(action: @escaping () -> Void) -> some View {
        Button("Save", action: action)
            .font(.system(size: 16, weight: .semibold))
            .themedNavigationButton()
    }
    
    // Apply Button
    static func applyButton(action: @escaping () -> Void) -> some View {
        Button("Apply", action: action)
            .font(.system(size: 16, weight: .semibold))
            .themedNavigationButton()
    }
    
    // Close Button
    static func closeButton(action: @escaping () -> Void) -> some View {
        Button("Close", action: action)
            .themedNavigationButton()
    }
    
    // Icon Button
    static func iconButton(systemName: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 18, weight: .medium))
        }
        .themedNavigationButton()
    }
    
    // Filter Button with Badge
    static func filterButton(hasActiveFilter: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            ZStack {
                Image(systemName: "line.3.horizontal.decrease")
                    .font(.system(size: 18, weight: .medium))
                
                if hasActiveFilter {
                    Circle()
                        .fill(AppColors.primaryPurple)
                        .frame(width: 8, height: 8)
                        .offset(x: 8, y: -8)
                }
            }
        }
        .themedNavigationButton()
    }
}
