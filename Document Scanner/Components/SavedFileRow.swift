//
//  SavedFileRow.swift
//  Document Scanner
//
//  Created by Jigar on 30/08/25.
//  Updated to use unified FileCard component
//

import SwiftUI

// MARK: - SavedFileRow (Legacy Wrapper)
// This maintains backward compatibility while using the unified FileCard
struct SavedFileRow: View {
    let file: SavedFile
    let onTap: () -> Void
    let onShare: () -> Void
    let onEdit: () -> Void
    let onDelete: () -> Void
    
    var body: some View {
        FileCard(
            file: file,
            onTap: onTap,
            onShare: onShare,
            onEdit: onEdit,
            onDelete: onDelete
        )
    }
}

// MARK: - Empty Recent Files View
struct EmptyRecentFilesView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "doc.text")
                .font(.system(size: 48, weight: .medium))
                .foregroundColor(Constants.Colors.textSecondary)
            
            VStack(spacing: 8) {
                Text("No Recent Files")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(Constants.Colors.textPrimary)
                
                Text("Your recently scanned documents and PDFs will appear here")
                    .font(.system(size: 14))
                    .foregroundColor(Constants.Colors.textSecondary)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(.vertical, 40)
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    VStack {
        SavedFileRow(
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
        
        EmptyRecentFilesView()
    }
    .padding()
}
