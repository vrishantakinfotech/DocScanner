//
//  PDFWatermarkEditorView.swift
//  Document Scanner
//
//  Created by Jigar on 30/08/25.
//

import SwiftUI
import PDFKit

struct PDFWatermarkEditorView: View {
    let pdfDocument: PDFDocument?
    let currentPage: Int
    let watermarkManager: WatermarkManager
    let onApply: (WatermarkConfiguration) -> Void
    
    @State private var selectedConfiguration: WatermarkConfiguration?
    @State private var showingCustomEditor = false
    @State private var previewImage: UIImage?
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        NavigationView {
            ZStack {
                Constants.Colors.backgroundStart.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // PDF Page Preview with Watermark
                        previewSection
                        
                        // Watermark Templates
                        templatesSection
                        
                        // Custom Watermark Options
                        customOptionsSection
                    }
                    .padding(.horizontal, Constants.Spacing.medium)
                    .padding(.bottom, 100)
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
                .disabled(selectedConfiguration == nil)
            )
        }
        .sheet(isPresented: $showingCustomEditor) {
            if let config = selectedConfiguration {
                WatermarkEditorView(configuration: config) { updatedConfig in
                    selectedConfiguration = updatedConfig
                    updatePreview()
                }
            }
        }
        .onAppear {
            generatePDFPagePreview()
        }
        .onChange(of: selectedConfiguration) { _ in
            updatePreview()
        }
    }
    
    // MARK: - Preview Section
    private var previewSection: some View {
        VStack(spacing: 16) {
            Text("Preview")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(Constants.Colors.textPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.white)
                    .frame(height: 300)
                    .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
                
                if let preview = previewImage {
                    Image(uiImage: preview)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(maxHeight: 280)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                } else {
                    VStack(spacing: 12) {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: Constants.Colors.primaryPurple))
                        
                        Text("Loading PDF page...")
                            .font(.system(size: 14))
                            .foregroundColor(Constants.Colors.textSecondary)
                    }
                }
                
                // Page indicator
                VStack {
                    HStack {
                        Spacer()
                        Text("Page \(currentPage + 1)")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(Color.black.opacity(0.7))
                            )
                    }
                    Spacer()
                }
                .padding(12)
            }
        }
    }
    
    // MARK: - Templates Section
    private var templatesSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Watermark Templates")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(Constants.Colors.textPrimary)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    // None option
                    PDFWatermarkTemplateCard(
                        title: "None",
                        subtitle: "Remove watermark",
                        icon: "xmark.circle",
                        color: .gray,
                        isSelected: selectedConfiguration == nil
                    ) {
                        selectedConfiguration = nil
                    }
                    
                    // Predefined templates
                    ForEach(watermarkManager.configurations, id: \.id) { config in
                        PDFWatermarkTemplateCard(
                            title: config.displayName,
                            subtitle: config.type.displayName,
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
    }
    
    // MARK: - Custom Options Section
    private var customOptionsSection: some View {
        VStack(spacing: 16) {
            Text("Custom Watermark")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(Constants.Colors.textPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 2), spacing: 12) {
                PDFWatermarkOptionButton(
                    title: "Text Watermark",
                    subtitle: "Add custom text",
                    icon: "textformat",
                    color: Constants.Colors.accentBlue
                ) {
                    createTextWatermark()
                }
                
                PDFWatermarkOptionButton(
                    title: "Company Logo",
                    subtitle: "Add your logo",
                    icon: "building.2",
                    color: Constants.Colors.accentOrange
                ) {
                    createLogoWatermark()
                }
                
                PDFWatermarkOptionButton(
                    title: "Date Stamp",
                    subtitle: "Current date/time",
                    icon: "calendar.badge.clock",
                    color: Constants.Colors.accentPink
                ) {
                    createTimestampWatermark()
                }
                
                PDFWatermarkOptionButton(
                    title: "Confidential",
                    subtitle: "Security marking",
                    icon: "lock.shield",
                    color: .red
                ) {
                    createConfidentialWatermark()
                }
            }
            
            // Edit button for selected watermark
            if let selectedConfig = selectedConfiguration {
                Button(action: {
                    showingCustomEditor = true
                }) {
                    HStack {
                        Image(systemName: "slider.horizontal.3")
                            .font(.system(size: 16, weight: .medium))
                        
                        Text("Customize \"\(selectedConfig.displayName)\"")
                            .font(.system(size: 16, weight: .medium))
                        
                        Spacer()
                        
                        Image(systemName: "chevron.right")
                            .font(.system(size: 14, weight: .medium))
                    }
                    .foregroundColor(Constants.Colors.primaryPurple)
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Constants.Colors.primaryPurple, lineWidth: 1)
                    )
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
    }
    
    // MARK: - Helper Methods
    private func generatePDFPagePreview() {
        guard let document = pdfDocument,
              let page = document.page(at: currentPage) else { return }
        
        DispatchQueue.global(qos: .userInitiated).async {
            let pageRect = page.bounds(for: .mediaBox)
            let scale: CGFloat = 2.0 // For better quality
            let scaledSize = CGSize(width: pageRect.width * scale, height: pageRect.height * scale)
            
            let renderer = UIGraphicsImageRenderer(size: scaledSize)
            let pageImage = renderer.image { context in
                // Fill with white background
                UIColor.white.setFill()
                context.fill(CGRect(origin: .zero, size: scaledSize))
                
                // Scale and draw the PDF page
                context.cgContext.scaleBy(x: scale, y: scale)
                context.cgContext.translateBy(x: 0, y: pageRect.height)
                context.cgContext.scaleBy(x: 1, y: -1)
                page.draw(with: .mediaBox, to: context.cgContext)
            }
            
            DispatchQueue.main.async {
                self.previewImage = pageImage
            }
        }
    }
    
    private func updatePreview() {
        guard let baseImage = previewImage,
              let config = selectedConfiguration else {
            return
        }
        
        DispatchQueue.global(qos: .userInitiated).async {
            let watermarkedImage = self.watermarkManager.applyWatermark(to: baseImage, with: config)
            
            DispatchQueue.main.async {
                self.previewImage = watermarkedImage
            }
        }
    }
    
    private func createTextWatermark() {
        let config = WatermarkConfiguration(
            type: .text,
            text: "Custom Text",
            position: .bottomRight,
            fontSize: 24,
            fontWeight: .medium,
            color: .black,
            opacity: 0.7,
            style: .shadow
        )
        selectedConfiguration = config
    }
    
    private func createLogoWatermark() {
        let config = WatermarkConfiguration(
            type: .logo,
            text: "Company Logo",
            position: .topLeft,
            opacity: 0.6,
            imageSize: 80
        )
        selectedConfiguration = config
    }
    
    private func createTimestampWatermark() {
        let config = WatermarkConfiguration(
            type: .timestamp,
            text: "Created on {date}",
            position: .bottomLeft,
            fontSize: 16,
            fontWeight: .regular,
            color: .gray,
            opacity: 0.8,
            style: .normal
        )
        selectedConfiguration = config
    }
    
    private func createConfidentialWatermark() {
        let config = WatermarkConfiguration(
            type: .text,
            text: "CONFIDENTIAL",
            position: .center,
            fontSize: 48,
            fontWeight: .bold,
            color: .red,
            opacity: 0.3,
            rotation: -45,
            style: .outline
        )
        selectedConfiguration = config
    }
    
    private func applyWatermark() {
        guard let config = selectedConfiguration else { return }
        
        let impact = UINotificationFeedbackGenerator()
        impact.notificationOccurred(.success)
        
        onApply(config)
        presentationMode.wrappedValue.dismiss()
    }
}

// MARK: - Supporting Views

struct PDFWatermarkTemplateCard: View {
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(color.opacity(0.1))
                        .frame(width: 80, height: 60)
                    
                    Image(systemName: icon)
                        .font(.system(size: 24, weight: .medium))
                        .foregroundColor(color)
                    
                    if isSelected {
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Constants.Colors.primaryPurple, lineWidth: 3)
                            .frame(width: 80, height: 60)
                    }
                }
                
                VStack(spacing: 4) {
                    Text(title)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Constants.Colors.textPrimary)
                        .lineLimit(1)
                    
                    Text(subtitle)
                        .font(.system(size: 12))
                        .foregroundColor(Constants.Colors.textSecondary)
                        .lineLimit(1)
                }
            }
            .frame(width: 100)
        }
        .buttonStyle(PlainButtonStyle())
        .scaleEffect(isSelected ? 1.05 : 1.0)
        .animation(Constants.Animation.smooth, value: isSelected)
    }
}

struct PDFWatermarkOptionButton: View {
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(color.opacity(0.1))
                        .frame(height: 80)
                    
                    Image(systemName: icon)
                        .font(.system(size: 28, weight: .medium))
                        .foregroundColor(color)
                }
                
                VStack(spacing: 4) {
                    Text(title)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Constants.Colors.textPrimary)
                        .lineLimit(1)
                    
                    Text(subtitle)
                        .font(.system(size: 14))
                        .foregroundColor(Constants.Colors.textSecondary)
                        .lineLimit(1)
                }
            }
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    PDFWatermarkEditorView(
        pdfDocument: nil,
        currentPage: 0,
        watermarkManager: WatermarkManager()
    ) { _ in }
}
