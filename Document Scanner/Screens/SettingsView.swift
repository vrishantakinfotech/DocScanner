//
//  SettingsView.swift
//  Document Scanner
//
//  Created by Jigar on 30/08/25.
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var themeManager: ThemeManager
    @State private var showingAppearanceSheet = false
    @State private var showingAbout = false
    
    var body: some View {
        NavigationView {
            List {
                // Appearance Section
                Section {
                    appearanceRow
                } header: {
                    Text("Appearance")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(Constants.Colors.textSecondary)
                }
                
                // App Section
                Section {
                    appInfoRows
                } header: {
                    Text("App")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(Constants.Colors.textSecondary)
                }
                
                // Support Section
                Section {
                    supportRows
                } header: {
                    Text("Support")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(Constants.Colors.textSecondary)
                }
                
                // About Section
                Section {
                    aboutRow
                } header: {
                    Text("About")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(Constants.Colors.textSecondary)
                }
            }
            .listStyle(InsetGroupedListStyle())
            .background(Constants.Colors.backgroundStart)
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
            .themedNavigationBar()
        }
        .sheet(isPresented: $showingAppearanceSheet) {
            AppearanceSettingsView(themeManager: themeManager)
        }
        .sheet(isPresented: $showingAbout) {
            AboutView()
        }
        .preferredColorScheme(themeManager.currentTheme.colorScheme)
        .id(themeManager.currentTheme) // Force view refresh when theme changes
    }
    
    // MARK: - Appearance Row
    private var appearanceRow: some View {
        Button(action: {
            showingAppearanceSheet = true
        }) {
            HStack(spacing: 16) {
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Constants.Colors.primaryPurple.opacity(0.1))
                        .frame(width: 32, height: 32)
                    
                    Image(systemName: themeManager.currentTheme.systemImage)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(Constants.Colors.primaryPurple)
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Appearance")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(Constants.Colors.textPrimary)
                    
                    Text(themeManager.currentTheme.displayName)
                        .font(.system(size: 14))
                        .foregroundColor(Constants.Colors.textSecondary)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Constants.Colors.textSecondary)
            }
            .padding(.vertical, 4)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    // MARK: - App Info Rows
    private var appInfoRows: some View {
        Group {
            SettingsRow(
                icon: "doc.viewfinder",
                iconColor: Constants.Colors.accentBlue,
                title: "Storage",
                subtitle: "Manage your files",
                action: {
                    // Navigate to storage management
                }
            )
            
            SettingsRow(
                icon: "icloud",
                iconColor: Constants.Colors.accentOrange,
                title: "iCloud Sync",
                subtitle: "Sync across devices",
                action: {
                    // Navigate to iCloud settings
                }
            )
            
            SettingsRow(
                icon: "bell",
                iconColor: Constants.Colors.accentPink,
                title: "Notifications",
                subtitle: "Manage notifications",
                action: {
                    // Navigate to notification settings
                }
            )
        }
    }
    
    // MARK: - Support Rows
    private var supportRows: some View {
        Group {
            SettingsRow(
                icon: "questionmark.circle",
                iconColor: Constants.Colors.accentGreen,
                title: "Help & FAQ",
                subtitle: "Get help and answers",
                action: {
                    // Open help
                }
            )
            
            SettingsRow(
                icon: "envelope",
                iconColor: Constants.Colors.accentBlue,
                title: "Contact Support",
                subtitle: "Get in touch",
                action: {
                    // Open contact support
                }
            )
            
            SettingsRow(
                icon: "star",
                iconColor: Constants.Colors.accentOrange,
                title: "Rate App",
                subtitle: "Rate on App Store",
                action: {
                    // Open App Store rating
                }
            )
        }
    }
    
    // MARK: - About Row
    private var aboutRow: some View {
        Button(action: {
            showingAbout = true
        }) {
            HStack(spacing: 16) {
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Constants.Colors.primaryPurple.opacity(0.1))
                        .frame(width: 32, height: 32)
                    
                    Image(systemName: "info.circle")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(Constants.Colors.primaryPurple)
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("About ProScan")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(Constants.Colors.textPrimary)
                    
                    Text("Version 1.0.0")
                        .font(.system(size: 14))
                        .foregroundColor(Constants.Colors.textSecondary)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Constants.Colors.textSecondary)
            }
            .padding(.vertical, 4)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Settings Row Component
struct SettingsRow: View {
    let icon: String
    let iconColor: Color
    let title: String
    let subtitle: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(iconColor.opacity(0.1))
                        .frame(width: 32, height: 32)
                    
                    Image(systemName: icon)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(iconColor)
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(Constants.Colors.textPrimary)
                    
                    Text(subtitle)
                        .font(.system(size: 14))
                        .foregroundColor(Constants.Colors.textSecondary)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Constants.Colors.textSecondary)
            }
            .padding(.vertical, 4)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Appearance Settings View
struct AppearanceSettingsView: View {
    @ObservedObject var themeManager: ThemeManager
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        NavigationView {
            List {
                Section {
                    ForEach(ThemeType.allCases, id: \.self) { theme in
                        AppearanceOptionRow(
                            theme: theme,
                            isSelected: themeManager.currentTheme == theme
                        ) {
                            withAnimation(.easeInOut(duration: 0.3)) {
                                themeManager.setTheme(theme)
                            }
                            
                            // Add haptic feedback
                            let impact = UIImpactFeedbackGenerator(style: .light)
                            impact.impactOccurred()
                            
                            // Force immediate UI update
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                themeManager.forceColorUpdate()
                            }
                        }
                    }
                } header: {
                    Text("Choose your preferred appearance")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(Constants.Colors.textSecondary)
                } footer: {
                    Text("System will automatically switch between light and dark modes based on your device settings.")
                        .font(.system(size: 13))
                        .foregroundColor(Constants.Colors.textSecondary)
                }
            }
            .listStyle(InsetGroupedListStyle())
            .background(Constants.Colors.backgroundStart)
            .navigationTitle("Appearance")
            .navigationBarTitleDisplayMode(.inline)
            .preferredColorScheme(themeManager.currentTheme.colorScheme)
            .id(themeManager.currentTheme) // Force view refresh when theme changes
            .navigationBarItems(
                trailing: ThemedNavigationBarItems.doneButton {
                    presentationMode.wrappedValue.dismiss()
                }
            )
            .themedNavigationBar()
        }
    }
}

// MARK: - Appearance Option Row
struct AppearanceOptionRow: View {
    let theme: ThemeType
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {
                // Theme preview
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(previewBackgroundColor)
                        .frame(width: 44, height: 44)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Constants.Colors.cardBorder, lineWidth: 1)
                        )
                    
                    Image(systemName: theme.systemImage)
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(previewIconColor)
                }
                
                // Theme info
                VStack(alignment: .leading, spacing: 4) {
                    Text(theme.displayName)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(Constants.Colors.textPrimary)
                    
                    Text(themeDescription)
                        .font(.system(size: 14))
                        .foregroundColor(Constants.Colors.textSecondary)
                }
                
                Spacer()
                
                // Selection indicator
                ZStack {
                    Circle()
                        .stroke(isSelected ? Constants.Colors.primaryPurple : Constants.Colors.textTertiary, lineWidth: 2)
                        .frame(width: 20, height: 20)
                    
                    if isSelected {
                        Circle()
                            .fill(Constants.Colors.primaryPurple)
                            .frame(width: 12, height: 12)
                    }
                }
            }
            .padding(.vertical, 8)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private var previewBackgroundColor: Color {
        switch theme {
        case .system:
            return Constants.Colors.backgroundSecondary
        case .light:
            return Constants.Colors.backgroundStart
        case .dark:
            return Constants.Colors.backgroundStart
        }
    }
    
    private var previewIconColor: Color {
        switch theme {
        case .system:
            return Constants.Colors.primaryPurple
        case .light:
            return Constants.Colors.primaryPurple
        case .dark:
            return Constants.Colors.primaryPurple
        }
    }
    
    private var themeDescription: String {
        switch theme {
        case .system:
            return "Matches your device settings"
        case .light:
            return "Always use light mode"
        case .dark:
            return "Always use dark mode"
        }
    }
}

// MARK: - About View
struct AboutView: View {
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 32) {
                    // App Icon and Info
                    VStack(spacing: 16) {
                        Image(systemName: "doc.text.viewfinder")
                            .font(.system(size: 80, weight: .medium))
                            .foregroundColor(Constants.Colors.primaryPurple)
                        
                        VStack(spacing: 8) {
                            Text("ProScan")
                                .font(.system(size: 28, weight: .bold))
                                .foregroundColor(Constants.Colors.textPrimary)
                            
                            Text("Version 1.0.0")
                                .font(.system(size: 16))
                                .foregroundColor(Constants.Colors.textSecondary)
                        }
                    }
                    
                    // Description
                    VStack(spacing: 16) {
                        Text("Professional Document Scanner")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(Constants.Colors.textPrimary)
                        
                        Text("Scan, edit, and manage your documents with powerful features including watermarking, PDF processing, and cloud sync.")
                            .font(.system(size: 16))
                            .foregroundColor(Constants.Colors.textSecondary)
                            .multilineTextAlignment(.center)
                            .lineSpacing(4)
                    }
                    
                    // Features
                    VStack(spacing: 16) {
                        Text("Features")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(Constants.Colors.textPrimary)
                        
                        VStack(spacing: 12) {
                            FeatureRow(icon: "doc.viewfinder", title: "Smart Document Scanning")
                            FeatureRow(icon: "photo.badge.plus", title: "Professional Watermarking")
                            FeatureRow(icon: "scissors", title: "PDF Split & Merge")
                            FeatureRow(icon: "signature", title: "Digital Signatures")
                            FeatureRow(icon: "icloud", title: "Cloud Sync")
                        }
                    }
                    
                    // Copyright
                    VStack(spacing: 8) {
                        Text("© 2024 ProScan")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Constants.Colors.textSecondary)
                        
                        Text("Made with ❤️ for productivity")
                            .font(.system(size: 14))
                            .foregroundColor(Constants.Colors.textTertiary)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 32)
            }
            .background(Constants.Colors.backgroundStart)
            .navigationTitle("About")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(
                trailing: ThemedNavigationBarItems.doneButton {
                    presentationMode.wrappedValue.dismiss()
                }
            )
            .themedNavigationBar()
        }
    }
}

// MARK: - Feature Row
struct FeatureRow: View {
    let icon: String
    let title: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(Constants.Colors.primaryPurple)
                .frame(width: 20)
            
            Text(title)
                .font(.system(size: 16))
                .foregroundColor(Constants.Colors.textPrimary)
            
            Spacer()
        }
    }
}

#Preview {
    SettingsView()
}
