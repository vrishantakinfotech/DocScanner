//
//  ThemeManager.swift
//  Document Scanner
//
//  Created by Jigar on 30/08/25.
//

import SwiftUI
import Foundation
import Combine

// MARK: - Theme Type
enum ThemeType: String, CaseIterable {
    case system = "System"
    case light = "Light"
    case dark = "Dark"
    
    var displayName: String {
        return self.rawValue
    }
    
    var systemImage: String {
        switch self {
        case .system:
            return "circle.lefthalf.filled"
        case .light:
            return "sun.max"
        case .dark:
            return "moon"
        }
    }
    
    var colorScheme: ColorScheme? {
        switch self {
        case .system:
            return nil
        case .light:
            return .light
        case .dark:
            return .dark
        }
    }
}

// MARK: - Theme Manager
class ThemeManager: ObservableObject {
    @Published var currentTheme: ThemeType = .system
    @Published var isDarkMode: Bool = false
    
    private let userDefaults = UserDefaults.standard
    private let themeKey = "SelectedTheme"
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        loadTheme()
        updateDarkModeStatus()
        setupAppearanceChangeListener()
    }
    
    func setTheme(_ theme: ThemeType) {
        currentTheme = theme
        userDefaults.set(theme.rawValue, forKey: themeKey)
        updateDarkModeStatus()
        
        // Force immediate UI update
        DispatchQueue.main.async {
            self.objectWillChange.send()
            // Post notification for other parts of the app to react
            NotificationCenter.default.post(name: .appearanceDidChange, object: nil)
        }
    }
    
    private func loadTheme() {
        if let themeString = userDefaults.string(forKey: themeKey),
           let theme = ThemeType(rawValue: themeString) {
            currentTheme = theme
        }
    }
    
    private func updateDarkModeStatus() {
        DispatchQueue.main.async {
            let newDarkMode: Bool
            switch self.currentTheme {
            case .system:
                newDarkMode = UITraitCollection.current.userInterfaceStyle == .dark
            case .light:
                newDarkMode = false
            case .dark:
                newDarkMode = true
            }
            
            // Only update if the value has changed to avoid unnecessary UI updates
            if self.isDarkMode != newDarkMode {
                self.isDarkMode = newDarkMode
                // Force UI update when dark mode status changes
                self.objectWillChange.send()
            }
        }
    }
    
    // Force update colors when theme changes
    func forceColorUpdate() {
        objectWillChange.send()
    }
    
    // MARK: - Appearance Change Listener
    private func setupAppearanceChangeListener() {
        // Use a timer to periodically check for appearance changes
        Timer.publish(every: 0.5, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.checkForAppearanceChange()
            }
            .store(in: &cancellables)
    }
    
    private func checkForAppearanceChange() {
        // Only update if we're using system theme
        if currentTheme == .system {
            let currentSystemDarkMode = UITraitCollection.current.userInterfaceStyle == .dark
            if isDarkMode != currentSystemDarkMode {
                handleAppearanceChange()
            }
        }
    }
    
    private func handleAppearanceChange() {
        updateDarkModeStatus()
        // Post notification for other parts of the app to react
        NotificationCenter.default.post(name: .appearanceDidChange, object: nil)
    }
}

// MARK: - Notification Names
extension Notification.Name {
    static let appearanceDidChange = Notification.Name("appearanceDidChange")
}

// MARK: - App Colors
// All colors are now defined in Assets.xcassets and accessed through AssetColors
// This provides centralized color management and easy theme switching
struct AppColors {
    // All color definitions moved to AssetColors.swift for centralized management
    // This struct now serves as a compatibility layer
}

