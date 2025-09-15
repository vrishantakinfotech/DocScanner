//
//  WatermarkView.swift
//  Document Scanner
//
//  Created by Jigar on 30/08/25.
//

import SwiftUI
import PhotosUI

struct WatermarkView: View {
    @StateObject private var watermarkManager = WatermarkManager()
    @State private var selectedTemplate: WatermarkConfiguration?
    @State private var showingCustomEditor = false
    @State private var showingImagePicker = false
    @State private var showingCamera = false
    @State private var selectedImage: UIImage?
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        NavigationView {
            ZStack {
                Constants.Colors.backgroundStart.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Header section
                        headerSection
                        
                        // Quick templates section
                        templatesSection
                        
                        // Custom watermark section
                        customSection
                        
                        // Preview section
                        previewSection
                    }
                    .padding(.horizontal, Constants.Spacing.medium)
                    .padding(.bottom, 100)
                }
            }
            .navigationTitle("Watermark")
            .navigationBarTitleDisplayMode(.large)
            .navigationBarItems(
                leading: Button("Cancel") {
                    presentationMode.wrappedValue.dismiss()
                },
                trailing: Button("Apply") {
                    applyWatermark()
                }
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(Constants.Colors.primaryPurple)
                .disabled(watermarkManager.selectedConfiguration == nil)
            )
        }
        .sheet(isPresented: $showingCustomEditor) {
            if let config = selectedTemplate {
                WatermarkEditorView(configuration: config) { updatedConfig in
                    watermarkManager.updateConfiguration(updatedConfig)
                    watermarkManager.selectedConfiguration = updatedConfig
                }
            }
        }
        .sheet(isPresented: $showingImagePicker) {
            ImagePicker(selectedImage: $selectedImage)
        }
        .fullScreenCover(isPresented: $showingCamera) {
            CameraView()
        }
        .onChange(of: selectedImage) { image in
            if let image = image {
                createImageWatermark(with: image)
            }
        }
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        VStack(spacing: 16) {
            Image(systemName: "photo.badge.plus")
                .font(.system(size: 48, weight: .medium))
                .foregroundColor(Constants.Colors.primaryPurple)
            
            VStack(spacing: 8) {
                Text("Add Watermark")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(Constants.Colors.textPrimary)
                
                Text("Protect your documents with custom watermarks")
                    .font(.system(size: 16))
                    .foregroundColor(Constants.Colors.textSecondary)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(.top, Constants.Spacing.large)
    }
    
    // MARK: - Templates Section
    private var templatesSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Quick Templates")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(Constants.Colors.textPrimary)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(watermarkManager.configurations, id: \.id) { template in
                        WatermarkTemplateCard(
                            template: template,
                            isSelected: watermarkManager.selectedConfiguration?.id == template.id
                        ) {
                            selectTemplate(template)
                        }
                    }
                }
                .padding(.horizontal, Constants.Spacing.medium)
            }
        }
    }
    
    // MARK: - Custom Section
    private var customSection: some View {
        VStack(spacing: 16) {
            Text("Create Custom")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(Constants.Colors.textPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 2), spacing: 12) {
                CustomWatermarkButton(
                    title: "Text Watermark",
                    subtitle: "Add custom text",
                    icon: "textformat",
                    color: Constants.Colors.accentBlue
                ) {
                    createTextWatermark()
                }
                
                CustomWatermarkButton(
                    title: "Image Watermark",
                    subtitle: "Use your image",
                    icon: "photo",
                    color: Constants.Colors.accentOrange
                ) {
                    showingImagePicker = true
                }
                
                CustomWatermarkButton(
                    title: "Timestamp",
                    subtitle: "Date and time",
                    icon: "clock",
                    color: Constants.Colors.accentPink
                ) {
                    createTimestampWatermark()
                }
                
                CustomWatermarkButton(
                    title: "From Camera",
                    subtitle: "Take new photo",
                    icon: "camera",
                    color: Constants.Colors.primaryPurple
                ) {
                    showingCamera = true
                }
            }
        }
    }
    
    // MARK: - Preview Section
    private var previewSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Preview")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(Constants.Colors.textPrimary)
                
                Spacer()
                
                if watermarkManager.selectedConfiguration != nil {
                    Button("Edit") {
                        editSelectedWatermark()
                    }
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(Constants.Colors.primaryPurple)
                }
            }
            
            if let selectedConfig = watermarkManager.selectedConfiguration {
                WatermarkPreviewCard(configuration: selectedConfig)
            } else {
                EmptyPreviewCard()
            }
        }
    }
    
    // MARK: - Actions
    private func selectTemplate(_ template: WatermarkConfiguration) {
        let impact = UIImpactFeedbackGenerator(style: .light)
        impact.impactOccurred()
        
        withAnimation(Constants.Animation.smooth) {
            watermarkManager.selectedConfiguration = template
        }
    }
    
    private func createTextWatermark() {
        let config = WatermarkConfiguration(
            type: .text,
            text: "Custom Text",
            position: .bottomRight,
            fontSize: 24,
            fontWeight: .medium,
            color: .white,
            opacity: 0.8,
            style: .shadow
        )
        
        selectedTemplate = config
        showingCustomEditor = true
    }
    
    private func createImageWatermark(with image: UIImage) {
        var config = WatermarkConfiguration(
            type: .image,
            position: .bottomRight,
            opacity: 0.7,
            imageSize: 80
        )
        config.image = image
        
        selectedTemplate = config
        showingCustomEditor = true
    }
    
    private func createTimestampWatermark() {
        let config = WatermarkConfiguration(
            type: .timestamp,
            text: "Scanned on {date}",
            position: .bottomLeft,
            fontSize: 16,
            fontWeight: .regular,
            color: .gray,
            opacity: 0.8,
            style: .normal
        )
        
        selectedTemplate = config
        showingCustomEditor = true
    }
    
    private func editSelectedWatermark() {
        guard let config = watermarkManager.selectedConfiguration else { return }
        selectedTemplate = config
        showingCustomEditor = true
    }
    
    private func applyWatermark() {
        // This would apply the watermark to the document
        // For now, we'll just dismiss and show a success message
        let impact = UINotificationFeedbackGenerator()
        impact.notificationOccurred(.success)
        
        print("Applying watermark: \(watermarkManager.selectedConfiguration?.displayName ?? "None")")
        presentationMode.wrappedValue.dismiss()
    }
}

// MARK: - Watermark Template Card
struct WatermarkTemplateCard: View {
    let template: WatermarkConfiguration
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 12) {
                // Preview
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.gray.opacity(0.1))
                        .frame(width: 120, height: 80)
                    
                    // Sample watermark preview
                    VStack {
                        if template.type == .image && template.image != nil {
                            Image(uiImage: template.image!)
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(width: 30, height: 30)
                        } else {
                            Text(template.processedText())
                                .font(.system(size: 12, weight: template.fontWeight))
                                .foregroundColor(template.color)
                                .opacity(template.opacity)
                                .lineLimit(2)
                                .multilineTextAlignment(.center)
                        }
                    }
                    .rotationEffect(.degrees(template.rotation))
                    
                    // Selection overlay
                    if isSelected {
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Constants.Colors.primaryPurple, lineWidth: 3)
                            .frame(width: 120, height: 80)
                    }
                }
                
                // Title
                VStack(spacing: 4) {
                    Text(template.displayName)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Constants.Colors.textPrimary)
                        .lineLimit(1)
                    
                    Text(template.type.displayName)
                        .font(.system(size: 12))
                        .foregroundColor(Constants.Colors.textSecondary)
                }
            }
            .frame(width: 120)
        }
        .buttonStyle(PlainButtonStyle())
        .scaleEffect(isSelected ? 1.05 : 1.0)
        .animation(Constants.Animation.smooth, value: isSelected)
    }
}

// MARK: - Custom Watermark Button
struct CustomWatermarkButton: View {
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
                        .font(.system(size: 32, weight: .medium))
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

// MARK: - Watermark Preview Card
struct WatermarkPreviewCard: View {
    let configuration: WatermarkConfiguration
    
    var body: some View {
        VStack(spacing: 16) {
            // Preview area
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.gray.opacity(0.1))
                    .frame(height: 200)
                
                // Sample document background
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.white)
                    .frame(width: 280, height: 180)
                    .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
                
                // Watermark preview
                VStack {
                    if configuration.type == .image, let image = configuration.image {
                        Image(uiImage: image)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: configuration.imageSize * 0.5, height: configuration.imageSize * 0.5)
                            .opacity(configuration.opacity)
                    } else {
                        Text(configuration.processedText())
                            .font(.system(size: configuration.fontSize * 0.6, weight: configuration.fontWeight))
                            .foregroundColor(configuration.color)
                            .opacity(configuration.opacity)
                            .multilineTextAlignment(.center)
                    }
                }
                .rotationEffect(.degrees(configuration.rotation))
                .position(getPreviewPosition())
            }
            
            // Configuration details
            VStack(spacing: 12) {
                HStack {
                    Label(configuration.type.displayName, systemImage: configuration.type.systemImage)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(Constants.Colors.textPrimary)
                    
                    Spacer()
                    
                    Text(configuration.position.rawValue)
                        .font(.system(size: 14))
                        .foregroundColor(Constants.Colors.textSecondary)
                }
                
                HStack {
                    Text("Opacity: \(Int(configuration.opacity * 100))%")
                        .font(.system(size: 14))
                        .foregroundColor(Constants.Colors.textSecondary)
                    
                    Spacer()
                    
                    if configuration.rotation != 0 {
                        Text("Rotation: \(Int(configuration.rotation))°")
                            .font(.system(size: 14))
                            .foregroundColor(Constants.Colors.textSecondary)
                    }
                }
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.white.opacity(0.5))
            )
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
        )
    }
    
    private func getPreviewPosition() -> CGPoint {
        let previewSize = CGSize(width: 280, height: 180)
        return configuration.position.point(in: previewSize, with: 10)
    }
}

// MARK: - Empty Preview Card
struct EmptyPreviewCard: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "photo.badge.plus")
                .font(.system(size: 48, weight: .medium))
                .foregroundColor(Constants.Colors.textSecondary)
            
            VStack(spacing: 8) {
                Text("No Watermark Selected")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(Constants.Colors.textPrimary)
                
                Text("Choose a template or create a custom watermark")
                    .font(.system(size: 14))
                    .foregroundColor(Constants.Colors.textSecondary)
                    .multilineTextAlignment(.center)
            }
        }
        .frame(height: 200)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
        )
    }
}

#Preview {
    WatermarkView()
}
