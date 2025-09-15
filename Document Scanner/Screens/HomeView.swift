//
//  HomeView.swift
//  Document Scanner
//
//  Created by Jigar on 30/08/25.
//

import SwiftUI

struct HomeView: View {
    @State private var searchText = ""
    @State private var isSearching = false
    @State private var showingCamera = false
    @State private var showingWatermark = false
    @State private var showingESign = false
    @StateObject private var fileManager = FileManager_Custom()
    @State private var showingFileViewer = false
    @State private var selectedFile: SavedFile?
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Header section
                    headerSection
                    
                    // Features grid
                    featuresSection
                    
                    // Recent files section
                    recentFilesSection
                }
                .padding(.bottom, 100) // Space for tab bar
            }
            .navigationBarHidden(true)
        }
        .fullScreenCover(isPresented: $showingCamera) {
            CameraView()
        }
        .sheet(isPresented: $showingWatermark) {
            PDFBrowserView()
        }
        .sheet(isPresented: $showingESign) {
            ESignPDFBrowserView()
        }
        .onReceive(NotificationCenter.default.publisher(for: .scanCodeTapped)) { _ in
            showingCamera = true
        }
        .onReceive(NotificationCenter.default.publisher(for: .watermarkTapped)) { _ in
            showingWatermark = true
        }
        .onReceive(NotificationCenter.default.publisher(for: .eSignTapped)) { _ in
            showingESign = true
        }
        .fullScreenCover(isPresented: $showingFileViewer) {
            if let file = selectedFile {
                FileViewerView(file: file, fileManager: fileManager)
            } else {
                Text("No file selected")
                    .foregroundColor(.white)
                    .background(Color.black)
            }
        }
        .onChange(of: showingFileViewer) { isShowing in
            if isShowing {
                print("🚀 fullScreenCover triggered - showingFileViewer: \(isShowing)")
                if let file = selectedFile {
                    print("📁 File found for FileViewerView: \(file.displayName)")
                } else {
                    print("❌ No file selected for FileViewerView")
                }
            }
        }
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        HStack {
            // App logo and title
            HStack(spacing: 8) {
                Image(systemName: "doc.text.viewfinder")
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundColor(Constants.Colors.primaryPurple)
                
                Text("ProScan")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(Constants.Colors.textPrimary)
            }
            
            Spacer()
            
            // Search button
            Button(action: {
                withAnimation(Constants.Animation.smooth) {
                    isSearching.toggle()
                }
            }) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(Color.gray)
                    .frame(width: 40, height: 40)
            }
            .buttonStyle(PlainButtonStyle())
        }
        .padding(.horizontal, Constants.Spacing.medium)
        .padding(.top, Constants.Spacing.medium)
    }
    
    // MARK: - Features Section
    private var featuresSection: some View {
        LazyVGrid(
            columns: Array(repeating: GridItem(.flexible(), spacing: 16), count: 4),
            spacing: 16
        ) {
            ForEach(FeatureItem.sampleFeatures) { feature in
                FeatureButton(feature: feature)
            }
        }
        .padding(.horizontal, Constants.Spacing.medium)
    }
    
    // MARK: - Recent Files Section
    private var recentFilesSection: some View {
        VStack(spacing: Constants.Spacing.medium) {
            // Section header
            HStack {
                Text("Recent Files")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(Constants.Colors.textPrimary)
                
                Spacer()
                
                Button(action: {
                    showAllFiles()
                }) {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(Constants.Colors.textSecondary)
                }
                .buttonStyle(PlainButtonStyle())
            }
            .padding(.horizontal, Constants.Spacing.medium)
            
            // Files list
            let recentFiles = fileManager.getRecentFiles(limit: 3)
            
            if recentFiles.isEmpty {
                EmptyFileListView(
                    title: "No Recent Files",
                    message: "Your recently scanned documents and PDFs will appear here",
                    icon: "doc.text"
                )
            } else {
                FileListContainer {
                    ForEach(recentFiles) { file in
                        FileListRow(isLast: file.id == recentFiles.last?.id) {
                            SavedFileRow(
                                file: file,
                                onTap: {
                                    print("🖱️ File tapped in HomeView: \(file.displayName)")
                                    print("📄 File type: \(file.type.rawValue)")
                                    print("🔗 File URL: \(file.fileURL)")
                                    print("📊 Before - selectedFile: \(selectedFile?.displayName ?? "nil")")
                                    print("📊 Before - showingFileViewer: \(showingFileViewer)")
                                    
                                    selectedFile = file
                                    showingFileViewer = true
                                    
                                    print("📊 After - selectedFile: \(selectedFile?.displayName ?? "nil")")
                                    print("📊 After - showingFileViewer: \(showingFileViewer)")
                                },
                                onShare: { shareFile(file) },
                                onEdit: { editFile(file) },
                                onDelete: { deleteFile(file) }
                            )
                        }
                    }
                }
            }
        }.background(AssetColors.backgroundPrimary)
    }
    
    private func showAllFiles() {
        let impact = UIImpactFeedbackGenerator(style: .light)
        impact.impactOccurred()
        print("Show all files tapped")
    }
    
    private func shareFile(_ file: SavedFile) {
        // Share functionality will be implemented in SavedFileRow
    }
    
    private func editFile(_ file: SavedFile) {
        selectedFile = file
        showingFileViewer = true
    }
    
    private func deleteFile(_ file: SavedFile) {
        fileManager.deleteFile(file)
        
        let impact = UINotificationFeedbackGenerator()
        impact.notificationOccurred(.success)
    }
}

// MARK: - Tab Bar
struct CustomTabBar: View {
    @Binding var selectedTab: Int
    
    var body: some View {
        HStack(spacing: 0) {
            TabBarButton(
                icon: selectedTab == 0 ? "house.fill" : "house",
                title: "Home",
                isSelected: selectedTab == 0,
                action: { selectedTab = 0 }
            )
            
            TabBarButton(
                icon: selectedTab == 1 ? "plus.app.fill" : "plus.app",
                title: "Files",
                isSelected: selectedTab == 1,
                action: { selectedTab = 1 }
            )
            
            TabBarButton(
                icon: selectedTab == 2 ? "star.fill" : "star",
                title: "Premium",
                isSelected: selectedTab == 2,
                action: { selectedTab = 2 }
            )
            
            TabBarButton(
                icon: selectedTab == 3 ? "gearshape.fill" : "gearshape",
                title: "Settings",
                isSelected: selectedTab == 3,
                action: { selectedTab = 3 }
            )
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 8)
        .padding(.bottom, 34) // Extra padding for home indicator
        .background(Color.clear)
        .ignoresSafeArea(.container, edges: .bottom)
    }
}

struct TabBarButton: View {
    let icon: String
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 22, weight: .medium))
                    .foregroundColor(isSelected ? Constants.Colors.primaryPurple : Color.gray)
                    .frame(height: 24)
                
                Text(title)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(isSelected ? Constants.Colors.primaryPurple : Color.gray)
            }
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Main Container View
struct MainHomeView: View {
    @State private var selectedTab = 0
    @StateObject private var themeManager = ThemeManager()
    
    var body: some View {
        ZStack {
            // Content based on selected tab
            switch selectedTab {
            case 0:
                HomeView()
            case 1:
                FilesTabView()
            case 2:
                PremiumPlaceholderView()
            case 3:
                SettingsView()
            default:
                HomeView()
            }
            
            // Custom tab bar
            VStack {
                Spacer()
                CustomTabBar(selectedTab: $selectedTab)
            }
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .onReceive(NotificationCenter.default.publisher(for: .switchToFilesTab)) { _ in
            selectedTab = 1
        }
        .environmentObject(themeManager)
        .preferredColorScheme(themeManager.currentTheme.colorScheme)
        .onReceive(themeManager.$currentTheme) { newTheme in
            // Force UI update when theme changes
            DispatchQueue.main.async {
                themeManager.forceColorUpdate()
            }
        }
        .onReceive(themeManager.$isDarkMode) { _ in
            // Force UI update when dark mode changes
            DispatchQueue.main.async {
                themeManager.forceColorUpdate()
            }
        }
        .id(themeManager.currentTheme) // Force view refresh when theme changes
    }
}

// MARK: - Placeholder Views
struct FilesPlaceholderView: View {
    var body: some View {
        VStack {
            Image(systemName: "folder")
                .font(.system(size: 60))
                .foregroundColor(Constants.Colors.textSecondary)
            Text("Files")
                .font(Constants.Fonts.title)
                .foregroundColor(Constants.Colors.textPrimary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(red: 0.96, green: 0.97, blue: 0.99))
    }
}

struct PremiumPlaceholderView: View {
    var body: some View {
        VStack {
            Image(systemName: "star")
                .font(.system(size: 60))
                .foregroundColor(Constants.Colors.accentOrange)
            Text("Premium")
                .font(Constants.Fonts.title)
                .foregroundColor(Constants.Colors.textPrimary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(red: 0.96, green: 0.97, blue: 0.99))
    }
}

struct AccountPlaceholderView: View {
    var body: some View {
        VStack {
            Image(systemName: "person")
                .font(.system(size: 60))
                .foregroundColor(Constants.Colors.textSecondary)
            Text("Account")
                .font(Constants.Fonts.title)
                .foregroundColor(Constants.Colors.textPrimary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(red: 0.96, green: 0.97, blue: 0.99))
    }
}

#Preview {
    MainHomeView()
}
