//
//  WatermarkEditorView.swift
//  Document Scanner
//
//  Created by Jigar on 30/08/25.
//

import SwiftUI
import PhotosUI

struct WatermarkEditorView: View {
    @State private var configuration: WatermarkConfiguration
    @State private var showingImagePicker = false
    @State private var selectedImage: UIImage?
    @Environment(\.presentationMode) var presentationMode
    
    let onSave: (WatermarkConfiguration) -> Void
    
    init(configuration: WatermarkConfiguration, onSave: @escaping (WatermarkConfiguration) -> Void) {
        self._configuration = State(initialValue: configuration)
        self.onSave = onSave
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Constants.Colors.backgroundStart.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Live preview
                        previewSection
                        
                        // Configuration sections
                        VStack(spacing: 20) {
                            if configuration.type == .text || configuration.type == .timestamp {
                                textConfigSection
                            }
                            
                            if configuration.type == .image || configuration.type == .logo {
                                imageConfigSection
                            }
                            
                            positionSection
                            styleSection
                            advancedSection
                        }
                        .padding(.horizontal, Constants.Spacing.medium)
                    }
                    .padding(.bottom, 100)
                }
            }
            .navigationTitle("Edit Watermark")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(
                leading: Button("Cancel") {
                    presentationMode.wrappedValue.dismiss()
                },
                trailing: Button("Save") {
                    saveConfiguration()
                }
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(Constants.Colors.primaryPurple)
            )
        }
        .sheet(isPresented: $showingImagePicker) {
            ImagePicker(selectedImage: $selectedImage)
        }
        .onChange(of: selectedImage) { image in
            if let image = image {
                configuration.image = image
            }
        }
    }
    
    // MARK: - Preview Section
    private var previewSection: some View {
        VStack(spacing: 16) {
            Text("Live Preview")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(Constants.Colors.textPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Constants.Spacing.medium)
            
            // Interactive preview
            ZStack {
                // Document background
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.white)
                    .frame(height: 250)
                    .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
                
                // Grid lines for positioning reference
                GridOverlayView()
                    .opacity(0.3)
                
                // Watermark preview
                if configuration.type == .image || configuration.type == .logo {
                    if let image = configuration.image {
                        Image(uiImage: image)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: configuration.imageSize, height: configuration.imageSize)
                            .opacity(configuration.opacity)
                            .rotationEffect(.degrees(configuration.rotation))
                            .position(getWatermarkPosition())
                    } else {
                        Image(systemName: "photo")
                            .font(.system(size: 40))
                            .foregroundColor(.gray)
                            .position(getWatermarkPosition())
                    }
                } else {
                    Text(configuration.processedText())
                        .font(.system(size: min(configuration.fontSize, 24), weight: configuration.fontWeight))
                        .foregroundColor(configuration.color)
                        .opacity(configuration.opacity)
                        .multilineTextAlignment(.center)
                        .rotationEffect(.degrees(configuration.rotation))
                        .position(getWatermarkPosition())
                        .lineLimit(3)
                }
                
                // Position indicators
                if configuration.position != .custom {
                    PositionIndicator(position: configuration.position)
                }
            }
            .frame(height: 250)
            .padding(.horizontal, Constants.Spacing.medium)
            .gesture(
                DragGesture()
                    .onChanged { value in
                        if configuration.position == .custom {
                            updateCustomPosition(value.location)
                        }
                    }
            )
        }
    }
    
    // MARK: - Text Configuration Section
    private var textConfigSection: some View {
        ConfigSection(title: "Text Settings", icon: "textformat") {
            VStack(spacing: 16) {
                // Text input
                VStack(alignment: .leading, spacing: 8) {
                    Text("Text Content")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(Constants.Colors.textPrimary)
                    
                    if configuration.type == .timestamp {
                        VStack(alignment: .leading, spacing: 8) {
                            TextField("Watermark text", text: $configuration.text)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                            
                            Text("Use {date} for current date and time")
                                .font(.system(size: 12))
                                .foregroundColor(Constants.Colors.textSecondary)
                        }
                    } else {
                        TextField("Enter watermark text", text: $configuration.text)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                    }
                }
                
                // Font size
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Font Size")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(Constants.Colors.textPrimary)
                        
                        Spacer()
                        
                        Text("\(Int(configuration.fontSize))")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(Constants.Colors.primaryPurple)
                    }
                    
                    Slider(value: $configuration.fontSize, in: 8...72, step: 1)
                        .accentColor(Constants.Colors.primaryPurple)
                }
                
                // Font weight
                VStack(alignment: .leading, spacing: 8) {
                    Text("Font Weight")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(Constants.Colors.textPrimary)
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(FontWeightOption.allCases, id: \.self) { weight in
                                FontWeightButton(
                                    weight: weight,
                                    isSelected: configuration.fontWeight == weight.fontWeight
                                ) {
                                    configuration.fontWeight = weight.fontWeight
                                }
                            }
                        }
                        .padding(.horizontal, Constants.Spacing.medium)
                    }
                }
                
                // Text color
                ColorPickerSection(
                    title: "Text Color",
                    selectedColor: $configuration.color
                )
            }
        }
    }
    
    // MARK: - Image Configuration Section
    private var imageConfigSection: some View {
        ConfigSection(title: "Image Settings", icon: "photo") {
            VStack(spacing: 16) {
                // Image selection
                VStack(alignment: .leading, spacing: 8) {
                    Text("Watermark Image")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(Constants.Colors.textPrimary)
                    
                    Button(action: {
                        showingImagePicker = true
                    }) {
                        HStack(spacing: 12) {
                            if let image = configuration.image {
                                Image(uiImage: image)
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .frame(width: 50, height: 50)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                                
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Image Selected")
                                        .font(.system(size: 16, weight: .medium))
                                        .foregroundColor(Constants.Colors.textPrimary)
                                    
                                    Text("Tap to change")
                                        .font(.system(size: 14))
                                        .foregroundColor(Constants.Colors.textSecondary)
                                }
                            } else {
                                Image(systemName: "photo.badge.plus")
                                    .font(.system(size: 24))
                                    .foregroundColor(Constants.Colors.primaryPurple)
                                
                                Text("Select Image")
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(Constants.Colors.primaryPurple)
                            }
                            
                            Spacer()
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.white.opacity(0.5))
                        )
                    }
                    .buttonStyle(PlainButtonStyle())
                }
                
                // Image size
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Image Size")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(Constants.Colors.textPrimary)
                        
                        Spacer()
                        
                        Text("\(Int(configuration.imageSize))")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(Constants.Colors.primaryPurple)
                    }
                    
                    Slider(value: $configuration.imageSize, in: 20...200, step: 5)
                        .accentColor(Constants.Colors.primaryPurple)
                }
            }
        }
    }
    
    // MARK: - Position Section
    private var positionSection: some View {
        ConfigSection(title: "Position", icon: "move.3d") {
            VStack(spacing: 16) {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3), spacing: 8) {
                    ForEach(WatermarkPosition.allCases.filter { $0 != .custom }, id: \.self) { position in
                        PositionButton(
                            position: position,
                            isSelected: configuration.position == position
                        ) {
                            configuration.position = position
                        }
                    }
                }
                
                // Custom position toggle
                Button(action: {
                    configuration.position = configuration.position == .custom ? .center : .custom
                }) {
                    HStack {
                        Image(systemName: "hand.draw")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(configuration.position == .custom ? .white : Constants.Colors.primaryPurple)
                        
                        Text("Custom Position")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(configuration.position == .custom ? .white : Constants.Colors.primaryPurple)
                        
                        Spacer()
                        
                        if configuration.position == .custom {
                            Image(systemName: "checkmark")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(.white)
                        }
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(configuration.position == .custom ? Constants.Colors.primaryPurple : Color.white.opacity(0.5))
                    )
                }
                .buttonStyle(PlainButtonStyle())
                
                if configuration.position == .custom {
                    Text("Drag the watermark in the preview above to set custom position")
                        .font(.system(size: 14))
                        .foregroundColor(Constants.Colors.textSecondary)
                        .multilineTextAlignment(.center)
                }
            }
        }
    }
    
    // MARK: - Style Section
    private var styleSection: some View {
        ConfigSection(title: "Style", icon: "paintbrush") {
            VStack(spacing: 16) {
                // Watermark style
                VStack(alignment: .leading, spacing: 8) {
                    Text("Style Effect")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(Constants.Colors.textPrimary)
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(WatermarkStyle.allCases, id: \.self) { style in
                                StyleButton(
                                    style: style,
                                    isSelected: configuration.style == style
                                ) {
                                    configuration.style = style
                                }
                            }
                        }
                        .padding(.horizontal, Constants.Spacing.medium)
                    }
                }
                
                // Opacity
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Opacity")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(Constants.Colors.textPrimary)
                        
                        Spacer()
                        
                        Text("\(Int(configuration.opacity * 100))%")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(Constants.Colors.primaryPurple)
                    }
                    
                    Slider(value: $configuration.opacity, in: 0.1...1.0, step: 0.05)
                        .accentColor(Constants.Colors.primaryPurple)
                }
            }
        }
    }
    
    // MARK: - Advanced Section
    private var advancedSection: some View {
        ConfigSection(title: "Advanced", icon: "gearshape") {
            VStack(spacing: 16) {
                // Rotation
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Rotation")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(Constants.Colors.textPrimary)
                        
                        Spacer()
                        
                        Text("\(Int(configuration.rotation))°")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(Constants.Colors.primaryPurple)
                    }
                    
                    Slider(value: $configuration.rotation, in: -180...180, step: 5)
                        .accentColor(Constants.Colors.primaryPurple)
                }
                
                // Margin (for non-custom positions)
                if configuration.position != .custom {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Margin")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(Constants.Colors.textPrimary)
                            
                            Spacer()
                            
                            Text("\(Int(configuration.margin))")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(Constants.Colors.primaryPurple)
                        }
                        
                        Slider(value: $configuration.margin, in: 0...50, step: 5)
                            .accentColor(Constants.Colors.primaryPurple)
                    }
                }
            }
        }
    }
    
    // MARK: - Helper Methods
    private func getWatermarkPosition() -> CGPoint {
        let previewSize = CGSize(width: UIScreen.main.bounds.width - 32, height: 250)
        
        if configuration.position == .custom {
            return CGPoint(
                x: configuration.customPosition.x * previewSize.width,
                y: configuration.customPosition.y * previewSize.height
            )
        } else {
            return configuration.position.point(in: previewSize, with: configuration.margin)
        }
    }
    
    private func updateCustomPosition(_ location: CGPoint) {
        let previewSize = CGSize(width: UIScreen.main.bounds.width - 32, height: 250)
        
        configuration.customPosition = CGPoint(
            x: max(0, min(1, location.x / previewSize.width)),
            y: max(0, min(1, location.y / previewSize.height))
        )
    }
    
    private func saveConfiguration() {
        let impact = UINotificationFeedbackGenerator()
        impact.notificationOccurred(.success)
        
        onSave(configuration)
        presentationMode.wrappedValue.dismiss()
    }
}

// MARK: - Supporting Views

struct ConfigSection<Content: View>: View {
    let title: String
    let icon: String
    let content: Content
    
    init(title: String, icon: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.icon = icon
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(Constants.Colors.primaryPurple)
                
                Text(title)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(Constants.Colors.textPrimary)
            }
            
            content
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
        )
    }
}

struct ColorPickerSection: View {
    let title: String
    @Binding var selectedColor: Color
    
    private let colors: [Color] = [
        .white, .black, .gray,
        .red, .orange, .yellow,
        .green, .blue, .purple,
        .pink, .brown, .cyan
    ]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(Constants.Colors.textPrimary)
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 6), spacing: 8) {
                ForEach(colors, id: \.self) { color in
                    Button(action: {
                        selectedColor = color
                    }) {
                        Circle()
                            .fill(color)
                            .frame(width: 32, height: 32)
                            .overlay(
                                Circle()
                                    .stroke(selectedColor == color ? Constants.Colors.primaryPurple : Color.clear, lineWidth: 3)
                                    .frame(width: 38, height: 38)
                            )
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
        }
    }
}

enum FontWeightOption: CaseIterable {
    case light, regular, medium, semibold, bold, heavy
    
    var fontWeight: Font.Weight {
        switch self {
        case .light: return .light
        case .regular: return .regular
        case .medium: return .medium
        case .semibold: return .semibold
        case .bold: return .bold
        case .heavy: return .heavy
        }
    }
    
    var displayName: String {
        switch self {
        case .light: return "Light"
        case .regular: return "Regular"
        case .medium: return "Medium"
        case .semibold: return "Semibold"
        case .bold: return "Bold"
        case .heavy: return "Heavy"
        }
    }
}

struct FontWeightButton: View {
    let weight: FontWeightOption
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            Text(weight.displayName)
                .font(.system(size: 14, weight: weight.fontWeight))
                .foregroundColor(isSelected ? .white : Constants.Colors.textPrimary)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(isSelected ? Constants.Colors.primaryPurple : Color.white.opacity(0.5))
                )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct PositionButton: View {
    let position: WatermarkPosition
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 4) {
                Image(systemName: position.systemImage)
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(isSelected ? .white : Constants.Colors.primaryPurple)
                
                Text(position.rawValue)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(isSelected ? .white : Constants.Colors.textPrimary)
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
            }
            .frame(height: 60)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? Constants.Colors.primaryPurple : Color.white.opacity(0.5))
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct StyleButton: View {
    let style: WatermarkStyle
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 8) {
                Image(systemName: style.systemImage)
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(isSelected ? .white : Constants.Colors.primaryPurple)
                
                Text(style.rawValue)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(isSelected ? .white : Constants.Colors.textPrimary)
                    .lineLimit(1)
            }
            .frame(width: 80, height: 60)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? Constants.Colors.primaryPurple : Color.white.opacity(0.5))
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct GridOverlayView: View {
    var body: some View {
        ZStack {
            // Vertical lines
            HStack {
                Spacer()
                Rectangle()
                    .fill(Color.gray)
                    .frame(width: 1)
                Spacer()
                Rectangle()
                    .fill(Color.gray)
                    .frame(width: 1)
                Spacer()
            }
            
            // Horizontal lines
            VStack {
                Spacer()
                Rectangle()
                    .fill(Color.gray)
                    .frame(height: 1)
                Spacer()
                Rectangle()
                    .fill(Color.gray)
                    .frame(height: 1)
                Spacer()
            }
        }
    }
}

struct PositionIndicator: View {
    let position: WatermarkPosition
    
    var body: some View {
        Circle()
            .fill(Constants.Colors.primaryPurple.opacity(0.3))
            .frame(width: 12, height: 12)
            .position(getIndicatorPosition())
    }
    
    private func getIndicatorPosition() -> CGPoint {
        let previewSize = CGSize(width: UIScreen.main.bounds.width - 32, height: 250)
        return position.point(in: previewSize, with: 20)
    }
}

#Preview {
    WatermarkEditorView(configuration: WatermarkConfiguration()) { _ in }
}
