//
//  SignatureLibraryView.swift
//  Document Scanner
//
//  Created by Jigar on 30/08/25.
//

import SwiftUI

struct SignatureLibraryView: View {
    
    @ObservedObject var signatureManager: SignatureManager
    @State private var showingDeleteAlert = false
    @State private var signatureToDelete: SavedSignature?
    
    let onSelect: (SavedSignature) -> Void
    @Environment(\.presentationMode) var presentationMode
    @StateObject private var themeManager = ThemeManager()
    
    var body: some View {
        NavigationView {
            ZStack {
                AssetColors.backgroundPrimary.ignoresSafeArea()
                
                if signatureManager.savedSignatures.isEmpty {
                    emptyStateView
                } else {
                    signaturesGridView
                }
            }
            .navigationTitle("Signature Library")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(
                leading: Button("Cancel") {
                    presentationMode.wrappedValue.dismiss()
                },
                trailing: Button("New") {
                    // This would open the signature editor
                    // For now, just dismiss
                    presentationMode.wrappedValue.dismiss()
                }
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(Constants.Colors.primaryPurple)
            )
            .themedNavigationBar()
        }
        .preferredColorScheme(themeManager.currentTheme.colorScheme)
        .alert("Delete Signature", isPresented: $showingDeleteAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                if let signature = signatureToDelete {
                    signatureManager.deleteSignature(signature)
                }
            }
        } message: {
            Text("Are you sure you want to delete this signature? This action cannot be undone.")
        }
    }
    
    // MARK: - Empty State View
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "folder")
                .font(.system(size: 60, weight: .medium))
                .foregroundColor(AssetColors.textSecondary)
            
            VStack(spacing: 8) {
                Text("No Saved Signatures")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(AssetColors.textPrimary)
                
                Text("Create your first signature to get started")
                    .font(.system(size: 16))
                    .foregroundColor(AssetColors.textSecondary)
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - Signatures Grid View
    private var signaturesGridView: some View {
        ScrollView {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 16), count: 2), spacing: 16) {
                ForEach(signatureManager.savedSignatures) { signature in
                    SignatureCardView(
                        signature: signature,
                        onSelect: {
                            onSelect(signature)
                        },
                        onDelete: {
                            signatureToDelete = signature
                            showingDeleteAlert = true
                        }
                    )
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
        }
    }
}

// MARK: - Signature Card View
struct SignatureCardView: View {
    let signature: SavedSignature
    let onSelect: () -> Void
    let onDelete: () -> Void
    
    var body: some View {
        Button(action: onSelect) {
            VStack(spacing: 12) {
                // Signature preview
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.white)
                        .frame(height: 80)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(AssetColors.textSecondary.opacity(0.3), lineWidth: 1)
                        )
                    
                    // Signature content
                    switch signature.signatureType {
                    case .drawn:
                        if let pathData = signature.drawnPathData {
                            DrawnSignaturePreview(pathData: pathData)
                        } else {
                            Image(systemName: "pencil.and.outline")
                                .font(.system(size: 24))
                                .foregroundColor(AssetColors.textSecondary)
                        }
                    case .typed:
                        Text(signature.text.isEmpty ? "Text" : signature.text)
                            .font(.custom(signature.fontName, size: signature.fontSize))
                            .foregroundColor(Color(hex: signature.color))
                    case .image:
                        if let imageData = signature.imageData,
                           let image = UIImage(data: imageData) {
                            Image(uiImage: image)
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(maxHeight: 60)
                        } else {
                            Image(systemName: "photo")
                                .font(.system(size: 24))
                                .foregroundColor(AssetColors.textSecondary)
                        }
                    }
                }
                
                // Signature info
                VStack(spacing: 4) {
                    Text(signature.name)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(AssetColors.textPrimary)
                        .lineLimit(1)
                    
                    Text(signature.signatureType.displayName)
                        .font(.system(size: 12))
                        .foregroundColor(AssetColors.textSecondary)
                    
                    if signature.isDefault {
                        Text("Default")
                            .font(.system(size: 10, weight: .medium))
                            .foregroundColor(Constants.Colors.primaryPurple)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(Constants.Colors.primaryPurple.opacity(0.1))
                            )
                    }
                }
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(AssetColors.backgroundSecondary)
            )
        }
        .buttonStyle(PlainButtonStyle())
        .contextMenu {
            Button(action: onSelect) {
                Label("Use Signature", systemImage: "checkmark")
            }
            
            Button(action: {
                // Set as default
            }) {
                Label("Set as Default", systemImage: "star")
            }
            
            Divider()
            
            Button(action: onDelete) {
                Label("Delete", systemImage: "trash")
            }
        }
    }
}

// MARK: - Drawn Signature Preview
struct DrawnSignaturePreview: View {
    let pathData: Data
    
    var body: some View {
        Canvas { context, size in
            // This would render the drawn signature
            // For now, show a placeholder
            context.stroke(
                Path { path in
                    path.move(to: CGPoint(x: 10, y: 40))
                    path.addLine(to: CGPoint(x: 70, y: 40))
                },
                with: .color(.black),
                lineWidth: 2
            )
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Color Extension
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

#Preview {
    SignatureLibraryView(signatureManager: SignatureManager()) { _ in
        // Select action
    }
}
