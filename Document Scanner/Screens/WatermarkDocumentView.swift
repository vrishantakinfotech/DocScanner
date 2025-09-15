//
//  WatermarkDocumentView.swift
//  Document Scanner
//
//  Created by Jigar on 30/08/25.
//

import SwiftUI

struct WatermarkDocumentView: View {
    @Binding var document: CapturedDocument
    @StateObject private var watermarkManager = WatermarkManager()
    @State private var selectedConfiguration: WatermarkConfiguration?
    @State private var showingEditor = false
    @State private var previewImage: UIImage?
    @State private var isApplying = false
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        NavigationView {
            ZStack {
                Constants.Colors.backgroundStart.ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Document preview with watermark
                    previewSection
                    
                    // Watermark options
                    optionsSection
                }
            }
            .navigationTitle("Add Watermark")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(
                leading: Button("Cancel") {
                    presentationMode.wrappedValue.dismiss()
                },
                trailing: Button("Apply") {
                    applyWatermark()
                }
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(Constants.Colors.primaryPurple)
                .disabled(selectedConfiguration == nil || isApplying)
            )
        }
        .sheet(isPresented: $showingEditor) {
            if let config = selectedConfiguration {
                WatermarkEditorView(configuration: config) { updatedConfig in
                    selectedConfiguration = updatedConfig
                    updatePreview()
                }
            }
        }
        .onAppear {
            generatePreview()
        }
        .onChange(of: selectedConfiguration) { _ in
            updatePreview()
        }
    }
    
    // MARK: - Preview Section
    private var previewSection: some View {
        ZStack {
            if let preview = previewImage {
                Image(uiImage: preview)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(maxHeight: 400)
                    .padding()
                    .background(Color.black)
            } else {
                Image(uiImage: document.processedImage)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(maxHeight: 400)
                    .padding()
                    .background(Color.black)
            }
            
            // Loading overlay
            if isApplying {
                ZStack {
                    Color.black.opacity(0.5)
                    
                    VStack(spacing: 12) {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .scaleEffect(1.2)
                        
                        Text("Applying Watermark...")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.white)
                    }
                    .padding(20)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.black.opacity(0.8))
                    )
                }
            }
        }
        .frame(maxHeight: .infinity)
    }
    
    // MARK: - Options Section
    private var optionsSection: some View {
        VStack(spacing: 20) {
            // Quick templates
            VStack(alignment: .leading, spacing: 12) {
                Text("Quick Templates")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(Constants.Colors.textPrimary)
                    .padding(.horizontal, Constants.Spacing.medium)
                
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        // None option
                        WatermarkQuickOption(
                            title: "None",
                            icon: "xmark.circle",
                            color: .gray,
                            isSelected: selectedConfiguration == nil
                        ) {
                            selectedConfiguration = nil
                        }
                        
                        ForEach(watermarkManager.configurations, id: \.id) { config in
                            WatermarkQuickOption(
                                title: config.displayName,
                                icon: config.type.systemImage,
                                color: Constants.Colors.primaryPurple,
                                isSelected: selectedConfiguration?.id == config.id
                            ) {
                                selectedConfiguration = config
                            }
                        }
                    }
                    .padding(.horizontal, Constants.Spacing.medium)
                }
            }
            
            // Custom watermark button
            if let selectedConfig = selectedConfiguration {
                VStack(spacing: 12) {
                    Button(action: {
                        showingEditor = true
                    }) {
                        HStack {
                            Image(systemName: "slider.horizontal.3")
                                .font(.system(size: 18, weight: .medium))
                                .foregroundColor(Constants.Colors.primaryPurple)
                            
                            Text("Customize Watermark")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(Constants.Colors.primaryPurple)
                            
                            Spacer()
                            
                            Image(systemName: "chevron.right")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(Constants.Colors.primaryPurple)
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Constants.Colors.primaryPurple, lineWidth: 1)
                        )
                    }
                    .buttonStyle(PlainButtonStyle())
                    
                    // Configuration summary
                    WatermarkSummaryCard(configuration: selectedConfig)
                }
                .padding(.horizontal, Constants.Spacing.medium)
            }
        }
        .padding(.bottom, 20)
        .background(
            Rectangle()
                .fill(.ultraThinMaterial)
                .frame(height: selectedConfiguration != nil ? 280 : 180)
        )
    }
    
    // MARK: - Helper Methods
    private func generatePreview() {
        previewImage = document.processedImage
    }
    
    private func updatePreview() {
        guard let config = selectedConfiguration else {
            previewImage = document.processedImage
            return
        }
        
        DispatchQueue.global(qos: .userInitiated).async {
            let watermarkedImage = watermarkManager.applyWatermark(to: document.processedImage, with: config)
            
            DispatchQueue.main.async {
                previewImage = watermarkedImage
            }
        }
    }
    
    private func applyWatermark() {
        guard let config = selectedConfiguration else {
            presentationMode.wrappedValue.dismiss()
            return
        }
        
        isApplying = true
        
        DispatchQueue.global(qos: .userInitiated).async {
            let watermarkedImage = watermarkManager.applyWatermark(to: document.processedImage, with: config)
            
            DispatchQueue.main.async {
                // Update document with watermarked image
                document.processedImage = watermarkedImage
                document.watermarkConfiguration = config
                document.hasWatermark = true
                
                let impact = UINotificationFeedbackGenerator()
                impact.notificationOccurred(.success)
                
                presentationMode.wrappedValue.dismiss()
            }
        }
    }
}

// MARK: - Supporting Views

struct WatermarkQuickOption: View {
    let title: String
    let icon: String
    let color: Color
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 8) {
                ZStack {
                    Circle()
                        .fill(isSelected ? color.opacity(0.2) : Color.gray.opacity(0.1))
                        .frame(width: 50, height: 50)
                    
                    Image(systemName: icon)
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(isSelected ? color : .gray)
                }
                
                Text(title)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(isSelected ? Constants.Colors.textPrimary : Constants.Colors.textSecondary)
                    .lineLimit(1)
            }
            .frame(width: 70)
        }
        .buttonStyle(PlainButtonStyle())
        .scaleEffect(isSelected ? 1.05 : 1.0)
        .animation(Constants.Animation.smooth, value: isSelected)
    }
}

struct WatermarkSummaryCard: View {
    let configuration: WatermarkConfiguration
    
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: configuration.type.systemImage)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(Constants.Colors.primaryPurple)
                
                Text(configuration.displayName)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(Constants.Colors.textPrimary)
                
                Spacer()
            }
            
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Position")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(Constants.Colors.textSecondary)
                    
                    Text(configuration.position.rawValue)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Constants.Colors.textPrimary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("Opacity")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(Constants.Colors.textSecondary)
                    
                    Text("\(Int(configuration.opacity * 100))%")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Constants.Colors.textPrimary)
                }
                
                if configuration.rotation != 0 {
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("Rotation")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(Constants.Colors.textSecondary)
                        
                        Text("\(Int(configuration.rotation))°")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Constants.Colors.textPrimary)
                    }
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white.opacity(0.8))
        )
    }
}

#Preview {
    WatermarkDocumentView(document: .constant(CapturedDocument(image: UIImage(systemName: "photo")!)))
}
