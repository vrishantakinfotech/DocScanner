//
//  FilesTabView.swift
//  Document Scanner
//
//  Created by Jigar on 30/08/25.
//

import SwiftUI

struct FilesTabView: View {
    @EnvironmentObject var themeManager: ThemeManager
    @StateObject private var fileManager = FileManager_Custom()
    @State private var searchText = ""
    @State private var selectedFilter: FileFilter = .all
    @State private var selectedSort: FileSortOption = .dateNewest
    @State private var showingFilterSheet = false
    @State private var showingSortSheet = false
    @State private var showingFileViewer = false
    @State private var selectedFile: SavedFile?
    @State private var isSearching = false
    
    private var filteredFiles: [SavedFile] {
        fileManager.searchFiles(query: searchText, filter: selectedFilter, sortOption: selectedSort)
    }
    
    var body: some View {
        ZStack {
            AssetColors.backgroundPrimary.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Custom header
                customHeader
                
                // Search and filter section
                searchAndFilterSection
                
                // Files list
                filesListSection
            }
        }
        .sheet(isPresented: $showingFilterSheet) {
            FilterSheet(selectedFilter: $selectedFilter)
        }
        .sheet(isPresented: $showingSortSheet) {
            SortSheet(selectedSort: $selectedSort)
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
                print("🚀 FilesTabView fullScreenCover triggered - showingFileViewer: \(isShowing)")
                if let file = selectedFile {
                    print("📁 FilesTabView - File found for FileViewerView: \(file.displayName)")
                } else {
                    print("❌ FilesTabView - No file selected for FileViewerView")
                }
            }
        }
        .preferredColorScheme(themeManager.currentTheme.colorScheme)
        .id(themeManager.currentTheme) // Force view refresh when theme changes
    }
    
    // MARK: - Custom Header
    private var customHeader: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Files")
                    .font(.system(size: 34, weight: .bold))
                    .foregroundColor(AssetColors.textPrimary)
                
                Spacer()
                
                HStack(spacing: 16) {
                    Button(action: {
                        showingSortSheet = true
                    }) {
                        Image(systemName: "arrow.up.arrow.down")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(Constants.Colors.primaryPurple)
                    }
                    
                    Button(action: {
                        showingFilterSheet = true
                    }) {
                        ZStack {
                            Image(systemName: "line.3.horizontal.decrease")
                                .font(.system(size: 18, weight: .medium))
                                .foregroundColor(Constants.Colors.primaryPurple)
                            
                            if selectedFilter != .all {
                                Circle()
                                    .fill(Constants.Colors.primaryPurple)
                                    .frame(width: 8, height: 8)
                                    .offset(x: 8, y: -8)
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, Constants.Spacing.medium)
            .padding(.top, 8)
            .padding(.bottom, 16)
        }
        .background(AssetColors.backgroundPrimary)
    }
    
    // MARK: - Search and Filter Section
    private var searchAndFilterSection: some View {
        VStack(spacing: 16) {
            // Search bar
            HStack {
                HStack {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(AssetColors.textSecondary)
                    
                    TextField("Search files...", text: $searchText)
                        .font(.system(size: 16))
                        .onTapGesture {
                            isSearching = true
                        }
                    
                    if !searchText.isEmpty {
                        Button(action: {
                            searchText = ""
                        }) {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 16))
                                .foregroundColor(AssetColors.textSecondary)
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(AssetColors.backgroundSecondary)
                        .shadow(color: AssetColors.shadowColor, radius: 2, x: 0, y: 1)
                )
                
                if isSearching {
                    Button("Cancel") {
                        searchText = ""
                        isSearching = false
                        hideKeyboard()
                    }
                    .font(.system(size: 16))
                    .foregroundColor(Constants.Colors.primaryPurple)
                }
            }
            .padding(.horizontal, Constants.Spacing.medium)
            
            // Quick filters
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(FileFilter.allCases, id: \.self) { filter in
                        FilterChip(
                            filter: filter,
                            isSelected: selectedFilter == filter,
                            count: fileManager.savedFiles.filter { filter.matches($0) }.count
                        ) {
                            selectedFilter = filter
                        }
                    }
                }
                .padding(.horizontal, Constants.Spacing.medium)
            }
        }
        .padding(.vertical, 16)
        .background(Color.black)
    }
    
    // MARK: - Files List Section
    private var filesListSection: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                if filteredFiles.isEmpty {
                    EmptyFilesView(
                        searchText: searchText,
                        selectedFilter: selectedFilter
                    )
                    .padding(.top, 60)
                } else {
                    // Results header
                    HStack {
                        Text("\(filteredFiles.count) file\(filteredFiles.count == 1 ? "" : "s")")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(AssetColors.textSecondary)
                        
                        if selectedFilter != .all {
                            Text("• \(selectedFilter.rawValue)")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(Constants.Colors.primaryPurple)
                        }
                        
                        Spacer()
                        
                        Text(selectedSort.rawValue)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(AssetColors.textSecondary)
                    }
                    .padding(.horizontal, Constants.Spacing.medium)
                    .padding(.vertical, 12)
                    
                    // Files list container
                    FileListContainer {
                        ForEach(filteredFiles) { file in
                            FileListRow(isLast: file.id == filteredFiles.last?.id) {
                                SavedFileRow(
                                    file: file,
                                    onTap: {
                                        print("🖱️ File tapped in FilesTabView: \(file.displayName)")
                                        print("📄 File type: \(file.type.rawValue)")
                                        print("🔗 File URL: \(file.fileURL)")
                                        print("📊 FilesTabView Before - selectedFile: \(selectedFile?.displayName ?? "nil")")
                                        print("📊 FilesTabView Before - showingFileViewer: \(showingFileViewer)")
                                        
                                        selectedFile = file
                                        showingFileViewer = true
                                        
                                        print("📊 FilesTabView After - selectedFile: \(selectedFile?.displayName ?? "nil")")
                                        print("📊 FilesTabView After - showingFileViewer: \(showingFileViewer)")
                                    },
                                    onShare: { shareFile(file) },
                                    onEdit: { editFile(file) },
                                    onDelete: { deleteFile(file) }
                                )
                            }
                        }
                    }
                }
            }
            .padding(.bottom, 100)
        }
        .background(AssetColors.backgroundPrimary)
    }
    
    // MARK: - Helper Methods
    private func shareFile(_ file: SavedFile) {
        // Share functionality handled in SavedFileRow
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
    
    private func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}

// MARK: - Filter Chip
struct FilterChip: View {
    let filter: FileFilter
    let isSelected: Bool
    let count: Int
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 8) {
                Image(systemName: filter.systemImage)
                    .font(.system(size: 14, weight: .medium))
                
                Text(filter.rawValue)
                    .font(.system(size: 14, weight: .medium))
                
                if count > 0 {
                    Text("\(count)")
                        .font(.system(size: 12, weight: .bold))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(
                            Capsule()
                                .fill(isSelected ? Color.white.opacity(0.3) : Constants.Colors.primaryPurple.opacity(0.1))
                        )
                }
            }
            .foregroundColor(isSelected ? .white : AssetColors.textPrimary)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(
                Capsule()
                    .fill(isSelected ? AssetColors.primaryPurple : AssetColors.backgroundSecondary)
                    .shadow(color: AssetColors.shadowColor, radius: 2, x: 0, y: 1)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Filter Sheet
struct FilterSheet: View {
    @Binding var selectedFilter: FileFilter
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        NavigationView {
            List {
                ForEach(FileFilter.allCases, id: \.self) { filter in
                    Button(action: {
                        selectedFilter = filter
                        presentationMode.wrappedValue.dismiss()
                    }) {
                        HStack {
                            Image(systemName: filter.systemImage)
                                .font(.system(size: 18, weight: .medium))
                                .foregroundColor(Constants.Colors.primaryPurple)
                                .frame(width: 24)
                            
                            Text(filter.rawValue)
                                .font(.system(size: 16))
                                .foregroundColor(AssetColors.textPrimary)
                            
                            Spacer()
                            
                            if selectedFilter == filter {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(Constants.Colors.primaryPurple)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            .navigationTitle("Filter Files")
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

// MARK: - Sort Sheet
struct SortSheet: View {
    @Binding var selectedSort: FileSortOption
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        NavigationView {
            List {
                ForEach(FileSortOption.allCases, id: \.self) { sortOption in
                    Button(action: {
                        selectedSort = sortOption
                        presentationMode.wrappedValue.dismiss()
                    }) {
                        HStack {
                            Image(systemName: sortOption.systemImage)
                                .font(.system(size: 18, weight: .medium))
                                .foregroundColor(Constants.Colors.primaryPurple)
                                .frame(width: 24)
                            
                            Text(sortOption.rawValue)
                                .font(.system(size: 16))
                                .foregroundColor(AssetColors.textPrimary)
                            
                            Spacer()
                            
                            if selectedSort == sortOption {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(Constants.Colors.primaryPurple)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            .navigationTitle("Sort Files")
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

// MARK: - Empty Files View
struct EmptyFilesView: View {
    let searchText: String
    let selectedFilter: FileFilter
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: searchText.isEmpty ? "folder" : "magnifyingglass")
                .font(.system(size: 60, weight: .medium))
                .foregroundColor(AssetColors.textSecondary)
            
            VStack(spacing: 8) {
                Text(emptyTitle)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(AssetColors.textPrimary)
                
                Text(emptyMessage)
                    .font(.system(size: 16))
                    .foregroundColor(AssetColors.textSecondary)
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity)
    }
    
    private var emptyTitle: String {
        if !searchText.isEmpty {
            return "No Results Found"
        } else if selectedFilter != .all {
            return "No \(selectedFilter.rawValue)"
        } else {
            return "No Files Yet"
        }
    }
    
    private var emptyMessage: String {
        if !searchText.isEmpty {
            return "Try adjusting your search terms or filters"
        } else if selectedFilter != .all {
            return "Files matching this filter will appear here"
        } else {
            return "Your scanned documents and PDFs will appear here"
        }
    }
}

#Preview {
    FilesTabView()
}
