//
//  RecentFileRow.swift
//  Document Scanner
//
//  Created by Jigar on 30/08/25.
//  Updated to use unified FileCard component
//

import SwiftUI

// MARK: - RecentFileRow (Legacy Wrapper)
// This maintains backward compatibility while using the unified FileCard
struct RecentFileRow: View {
    let file: RecentFile
    @State private var isPressed = false
    
    var body: some View {
        // Convert RecentFile to SavedFile for unified display
        if let savedFile = convertToSavedFile(file) {
            FileCard(
                file: savedFile,
                onTap: openFile,
                onShare: shareFile,
                onEdit: showMoreOptions,
                onDelete: { }
            )
        } else {
            // Fallback to simple display if conversion fails
            HStack(spacing: 16) {
                Image(systemName: file.thumbnailName)
                    .font(.system(size: 24, weight: .medium))
                    .foregroundColor(AssetColors.primaryPurple)
                    .frame(width: 50, height: 50)
                    .background(AssetColors.primaryPurple.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(file.title)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(AssetColors.textPrimary)
                        .lineLimit(1)
                    
                    Text(file.subtitle)
                        .font(.system(size: 14))
                        .foregroundColor(AssetColors.textSecondary)
                    
                    HStack(spacing: 4) {
                        Text(file.date)
                            .font(.system(size: 12))
                            .foregroundColor(AssetColors.textSecondary)
                        
                        Circle()
                            .fill(AssetColors.textSecondary)
                            .frame(width: 2, height: 2)
                        
                        Text(file.size)
                            .font(.system(size: 12))
                            .foregroundColor(AssetColors.textSecondary)
                    }
                }
                
                Spacer()
            }
            .padding(.vertical, 12)
            .onTapGesture {
                openFile()
            }
        }
    }
    
    // MARK: - Helper Methods
    private func convertToSavedFile(_ recentFile: RecentFile) -> SavedFile? {
        // This is a simplified conversion - in a real app, you'd want to maintain
        // the actual SavedFile reference or reconstruct it properly
        return nil // For now, return nil to use fallback
    }
    
    private func openFile() {
        let impact = UIImpactFeedbackGenerator(style: .light)
        impact.impactOccurred()
        print("Opening file: \(file.title)")
    }
    
    private func shareFile() {
        let impact = UIImpactFeedbackGenerator(style: .light)
        impact.impactOccurred()
        print("Sharing file: \(file.title)")
    }
    
    private func showMoreOptions() {
        let impact = UIImpactFeedbackGenerator(style: .light)
        impact.impactOccurred()
        print("More options for: \(file.title)")
    }
}

#Preview {
    VStack {
        ForEach(RecentFile.sampleFiles) { file in
            RecentFileRow(file: file)
            
            if file.id != RecentFile.sampleFiles.last?.id {
                Divider()
                    .padding(.leading, 66)
            }
        }
    }
    .padding()
    .background(Constants.Colors.cardBackground)
}
