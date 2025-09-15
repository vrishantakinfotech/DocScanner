//
//  FileCard.swift
//  Document Scanner
//
//  Created on 2025-01-09.
//

import SwiftUI

// MARK: - Unified File Card Component
// This is the standard file card design used across all views
// Based on the Files tab design for consistency

struct FileCard: View {
    let file: SavedFile
    let onTap: () -> Void
    let onShare: () -> Void
    let onEdit: () -> Void
    let onDelete: () -> Void
    
    @State private var showingShareSheet = false
    @State private var showingDeleteAlert = false
    @State private var showingRenameDialog = false
    @State private var newFileName = ""
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {
                // File thumbnail
                fileIconView
                    .padding(.leading, 10)
                
                // File details
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(file.displayName)
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(AssetColors.textPrimary)
                            .lineLimit(1)
                        
                        if file.isFavorite {
                            Image(systemName: "heart.fill")
                                .font(.system(size: 12))
                                .foregroundColor(.red)
                        }
                        
                        if file.hasWatermark {
                            Image(systemName: "photo.badge.plus")
                                .font(.system(size: 12))
                                .foregroundColor(AssetColors.primaryPurple)
                        }
                        
                        Spacer()
                    }
                    
                    HStack {
                        Text(file.type.rawValue)
                            .font(.system(size: 14))
                            .foregroundColor(AssetColors.textSecondary)
                        
                        if let pageCount = file.pageCount {
                            Text("• \(pageCount) page\(pageCount == 1 ? "" : "s")")
                                .font(.system(size: 14))
                                .foregroundColor(AssetColors.textSecondary)
                        }
                        
                        Spacer()
                        
                        Text(file.formattedFileSize)
                            .font(.system(size: 12))
                            .foregroundColor(AssetColors.textSecondary)
                    }
                    
                    Text(file.formattedCreatedDate)
                        .font(.system(size: 12))
                        .foregroundColor(AssetColors.textSecondary)
                }
                
                // Context menu button
                Menu {
                    Button(action: {
                        showingShareSheet = true
                    }) {
                        Label("Share", systemImage: "square.and.arrow.up")
                    }
                    
                    Button(action: {
                        newFileName = file.displayName
                        showingRenameDialog = true
                    }) {
                        Label("Rename", systemImage: "pencil")
                    }
                    
                    Button(action: onEdit) {
                        Label("Edit", systemImage: "square.and.pencil")
                    }
                    
                    Divider()
                    
                    Button(action: {
                        showingDeleteAlert = true
                    }) {
                        Label("Delete", systemImage: "trash")
                    }
                    .foregroundColor(.red)
                    
                } label: {
                    Image(systemName: "ellipsis")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(AssetColors.textSecondary)
                        .frame(width: 32, height: 32)
                        .background(Circle().fill(AssetColors.backgroundTertiary))
                }
                .buttonStyle(PlainButtonStyle())
                .padding(.trailing, 10)
            }
            .padding(.vertical, 12)
        }
        .buttonStyle(PlainButtonStyle())
        .contextMenu {
            Button(action: {
                showingShareSheet = true
            }) {
                Label("Share", systemImage: "square.and.arrow.up")
            }
            
            Button(action: {
                newFileName = file.displayName
                showingRenameDialog = true
            }) {
                Label("Rename", systemImage: "pencil")
            }
            
            Button(action: onEdit) {
                Label("Edit", systemImage: "square.and.pencil")
            }
            
            Button(action: {
                showingDeleteAlert = true
            }) {
                Label("Delete", systemImage: "trash")
            }
        }
        .sheet(isPresented: $showingShareSheet) {
            ShareSheet(items: [file.fileURL])
        }
        .alert("Delete File", isPresented: $showingDeleteAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                onDelete()
            }
        } message: {
            Text("Are you sure you want to delete \"\(file.displayName)\"? This action cannot be undone.")
        }
        .alert("Rename File", isPresented: $showingRenameDialog) {
            TextField("File name", text: $newFileName)
            Button("Cancel", role: .cancel) { }
            Button("Rename") {
                if !newFileName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    // This would call fileManager.renameFile in the parent view
                    // For now, we'll just trigger the onEdit callback
                }
            }
        } message: {
            Text("Enter a new name for the file")
        }
    }
    
    // MARK: - File Icon View
    private var fileIconView: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8)
                .fill(getFileColor().opacity(0.1))
                .frame(width: 50, height: 50)
            
            if let thumbnailData = file.thumbnailData,
               let thumbnail = UIImage(data: thumbnailData) {
                Image(uiImage: thumbnail)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 50, height: 50)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
            } else {
                Image(systemName: file.type.systemImage)
                    .font(.system(size: 24, weight: .medium))
                    .foregroundColor(getFileColor())
            }
            
            // Status indicator
            if file.status != .completed {
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        Image(systemName: file.status.systemImage)
                            .font(.system(size: 10, weight: .medium))
                            .foregroundColor(.white)
                            .padding(4)
                            .background(Circle().fill(getStatusColor()))
                    }
                }
            }
        }
    }
    
    // MARK: - Helper Methods
    private func getFileColor() -> Color {
        switch file.type.color {
        case "accentBlue":
            return AssetColors.accentBlue
        case "accentOrange":
            return AssetColors.accentOrange
        case "primaryPurple":
            return AssetColors.primaryPurple
        default:
            return AssetColors.primaryPurple
        }
    }
    
    private func getStatusColor() -> Color {
        switch file.status.color {
        case "accentOrange":
            return AssetColors.accentOrange
        case "accentGreen":
            return AssetColors.accentGreen
        case "accentRed":
            return AssetColors.accentRed
        default:
            return AssetColors.primaryPurple
        }
    }
}

// MARK: - File List Container
// This provides the consistent container styling for file lists
struct FileListContainer<Content: View>: View {
    let content: Content
    
    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }
    
    var body: some View {
        VStack(spacing: 0) {
            content
        }
        .background(AssetColors.backgroundSecondary)
        .cornerRadius(12)
        .padding(.horizontal, 10)
    }
}

// MARK: - File List Row
// This provides the consistent row styling with dividers
struct FileListRow<Content: View>: View {
    let isLast: Bool
    let content: Content
    
    init(isLast: Bool = false, @ViewBuilder content: () -> Content) {
        self.isLast = isLast
        self.content = content()
    }
    
    var body: some View {
        VStack(spacing: 0) {
            content
                .padding(.bottom, isLast ? 0 : 5)
            
            if !isLast {
                Divider()
                    .padding(.leading, 74)
                    .padding(.trailing, 10)
            }
        }
    }
}

// MARK: - Empty State View
struct EmptyFileListView: View {
    let title: String
    let message: String
    let icon: String
    
    init(title: String = "No Files", 
         message: String = "Your files will appear here", 
         icon: String = "doc.text") {
        self.title = title
        self.message = message
        self.icon = icon
    }
    
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 48, weight: .medium))
                .foregroundColor(AssetColors.textSecondary)
            
            VStack(spacing: 8) {
                Text(title)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(AssetColors.textPrimary)
                
                Text(message)
                    .font(.system(size: 14))
                    .foregroundColor(AssetColors.textSecondary)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(.vertical, 40)
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Preview
#Preview {
    VStack {
        FileCard(
            file: SavedFile(
                name: "Sample Document",
                type: .pdf,
                fileURL: URL(fileURLWithPath: "/tmp/sample.pdf"),
                fileSize: 1024000
            ),
            onTap: { },
            onShare: { },
            onEdit: { },
            onDelete: { }
        )
        
        Divider()
        
        EmptyFileListView()
    }
    .padding()
    .background(AssetColors.backgroundPrimary)
}

