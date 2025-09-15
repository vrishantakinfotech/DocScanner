//
//  PostCaptureView.swift
//  Document Scanner
//
//  Created by Jigar on 30/08/25.
//

import SwiftUI
import UIKit

struct PostCaptureView: View {
    @State private var document: CapturedDocument
    @State private var selectedAction: PostCaptureAction?
    @State private var showingCropView = false
    @State private var showingFilterView = false
    @State private var showingResizeView = false
    @State private var showingWatermarkView = false
    @State private var isProcessingAuto = false
    
    let onDismiss: () -> Void
    
    init(document: CapturedDocument, onDismiss: @escaping () -> Void) {
        self._document = State(initialValue: document)
        self.onDismiss = onDismiss
    }
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                headerView
                
                // Image preview
                imagePreviewView
                
                // Action buttons
                actionButtonsView
            }
        }
        .preferredColorScheme(.dark)
        .sheet(isPresented: $showingCropView) {
            CropView(document: $document)
        }
        .sheet(isPresented: $showingFilterView) {
            FilterView(document: $document)
        }
        .sheet(isPresented: $showingResizeView) {
            ResizeView(document: $document)
        }
        .sheet(isPresented: $showingWatermarkView) {
            WatermarkDocumentView(document: $document)
        }
    }
    
    // MARK: - Header
    private var headerView: some View {
        HStack {
            Button("Cancel") {
                onDismiss()
            }
            .font(.system(size: 16, weight: .medium))
            .foregroundColor(.white)
            
            Spacer()
            
            Text("Scan Preview")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
            
            Spacer()
            
            Button("Save") {
                saveDocument()
            }
            .font(.system(size: 16, weight: .semibold))
            .foregroundColor(.blue)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
    }
    
    // MARK: - Image Preview
    private var imagePreviewView: some View {
        GeometryReader { geometry in
            ScrollView([.horizontal, .vertical]) {
                Image(uiImage: document.processedImage)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(maxWidth: geometry.size.width, maxHeight: geometry.size.height)
                    .clipped()
                    .overlay(
                        // Processing indicator
                        Group {
                            if isProcessingAuto {
                                ZStack {
                                    Color.black.opacity(0.5)
                                    
                                    VStack(spacing: 12) {
                                        ProgressView()
                                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                            .scaleEffect(1.2)
                                        
                                        Text("Auto Processing...")
                                            .font(.system(size: 16, weight: .medium))
                                            .foregroundColor(.white)
                                    }
                                }
                            }
                        }
                    )
            }
        }
        .frame(maxHeight: .infinity)
        .background(Color.gray.opacity(0.1))
    }
    
    // MARK: - Action Buttons
    private var actionButtonsView: some View {
        VStack(spacing: 20) {
            // Primary actions row
            HStack(spacing: 16) {
                ForEach([PostCaptureAction.auto, .retake, .crop], id: \.self) { action in
                    ActionButton(action: action, isSelected: selectedAction == action) {
                        handleAction(action)
                    }
                }
            }
            
            // Secondary actions row
            HStack(spacing: 16) {
                ForEach([PostCaptureAction.filter, .resize, .watermark], id: \.self) { action in
                    ActionButton(action: action, isSelected: selectedAction == action) {
                        handleAction(action)
                    }
                }
            }
            
            // Save button row
            HStack(spacing: 16) {
                ActionButton(action: .save, isSelected: selectedAction == .save) {
                    handleAction(.save)
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 24)
        .background(
            Rectangle()
                .fill(Color.black.opacity(0.8))
                .blur(radius: 20)
        )
    }
    
    private func handleAction(_ action: PostCaptureAction) {
        selectedAction = action
        
        switch action {
        case .auto:
            performAutoProcessing()
        case .retake:
            onDismiss()
        case .crop:
            showingCropView = true
        case .filter:
            showingFilterView = true
        case .resize:
            showingResizeView = true
        case .watermark:
            showingWatermarkView = true
        case .save:
            saveDocument()
        }
    }
    
    private func performAutoProcessing() {
        isProcessingAuto = true
        
        // Simulate auto processing with delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            // Apply auto enhancements
            let processedImage = applyAutoEnhancements(to: document.processedImage)
            document.processedImage = processedImage
            document.isAutoProcessed = true
            
            isProcessingAuto = false
            selectedAction = nil
        }
    }
    
    private func applyAutoEnhancements(to image: UIImage) -> UIImage {
        // Apply automatic enhancements like contrast, brightness, etc.
        // This is a placeholder - in a real app, you'd implement actual image processing
        return image
    }
    
    private func saveDocument() {
        // Save the document to the app's storage
        // This would typically involve saving to Core Data or file system
        print("Saving document...")
        onDismiss()
    }
}

// MARK: - Action Button
struct ActionButton: View {
    let action: PostCaptureAction
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 8) {
                ZStack {
                    Circle()
                        .fill(getBackgroundColor())
                        .frame(width: 56, height: 56)
                    
                    Image(systemName: action.systemImage)
                        .font(.system(size: 24, weight: .medium))
                        .foregroundColor(.white)
                }
                
                Text(action.rawValue)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.white)
                    .lineLimit(1)
            }
        }
        .scaleEffect(isSelected ? 1.1 : 1.0)
        .animation(.easeInOut(duration: 0.2), value: isSelected)
    }
    
    private func getBackgroundColor() -> Color {
        switch action.backgroundColor {
        case "primaryPurple":
            return Constants.Colors.primaryPurple
        case "accentOrange":
            return Constants.Colors.accentOrange
        case "accentBlue":
            return Constants.Colors.accentBlue
        case "accentPink":
            return Constants.Colors.accentPink
        case "secondaryPurple":
            return Constants.Colors.secondaryPurple
        default:
            return Constants.Colors.primaryPurple
        }
    }
}

// MARK: - Crop View
struct CropView: View {
    @Binding var document: CapturedDocument
    @Environment(\.presentationMode) var presentationMode
    @State private var cropRect: CGRect = CGRect(x: 0.1, y: 0.1, width: 0.8, height: 0.8)
    @State private var isAdjusting = false
    @State private var originalImage: UIImage
    
    init(document: Binding<CapturedDocument>) {
        self._document = document
        self._originalImage = State(initialValue: document.wrappedValue.processedImage)
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.black.ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Image with crop overlay
                    GeometryReader { geometry in
                        ZStack {
                            Image(uiImage: originalImage)
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(maxWidth: geometry.size.width, maxHeight: geometry.size.height)
                                .clipped()
                            
                            // Crop overlay
                            CropOverlay(
                                cropRect: $cropRect,
                                isAdjusting: $isAdjusting,
                                imageSize: originalImage.size,
                                containerSize: geometry.size
                            )
                        }
                    }
                    .frame(maxHeight: .infinity)
                    .background(Color.black)
                    
                    // Controls
                    VStack(spacing: 16) {
                        HStack(spacing: 20) {
                            Button("Reset") {
                                let impact = UIImpactFeedbackGenerator(style: .light)
                                impact.impactOccurred()
                                
                                withAnimation(.spring()) {
                                    cropRect = CGRect(x: 0.1, y: 0.1, width: 0.8, height: 0.8)
                                }
                            }
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.white)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 12)
                            .background(
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(Color.white.opacity(0.2))
                            )
                            
                            Spacer()
                            
                            Button("Auto Detect") {
                                let impact = UIImpactFeedbackGenerator(style: .light)
                                impact.impactOccurred()
                                
                                // Auto-detect document edges (simplified)
                                withAnimation(.spring()) {
                                    cropRect = detectDocumentBounds()
                                }
                            }
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.white)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 12)
                            .background(
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(Constants.Colors.primaryPurple)
                            )
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 16)
                    }
                    .background(Color.black.opacity(0.9))
                }
            }
            .navigationTitle("Crop Document")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(
                leading: Button("Cancel") {
                    presentationMode.wrappedValue.dismiss()
                },
                trailing: Button("Apply") {
                    applyCrop()
                    presentationMode.wrappedValue.dismiss()
                }
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(Constants.Colors.primaryPurple)
            )
        }
        .preferredColorScheme(.dark)
    }
    
    private func detectDocumentBounds() -> CGRect {
        // Simplified auto-detection - in a real app, you'd use computer vision
        return CGRect(x: 0.05, y: 0.05, width: 0.9, height: 0.9)
    }
    
    private func applyCrop() {
        let impact = UINotificationFeedbackGenerator()
        impact.notificationOccurred(.success)
        
        // Apply the crop to the document
        document.cropRect = cropRect
        
        // Crop the actual image
        if let croppedImage = cropImage(originalImage, with: cropRect) {
            document.processedImage = croppedImage
        }
        
        print("Applied crop: \(cropRect)")
    }
    
    private func cropImage(_ image: UIImage, with rect: CGRect) -> UIImage? {
        guard let cgImage = image.cgImage else { return nil }
        
        // Convert relative coordinates to actual pixel coordinates
        let imageWidth = CGFloat(cgImage.width)
        let imageHeight = CGFloat(cgImage.height)
        
        let cropX = rect.origin.x * imageWidth
        let cropY = rect.origin.y * imageHeight
        let cropWidth = rect.size.width * imageWidth
        let cropHeight = rect.size.height * imageHeight
        
        let cropRect = CGRect(x: cropX, y: cropY, width: cropWidth, height: cropHeight)
        
        guard let croppedCGImage = cgImage.cropping(to: cropRect) else { return nil }
        
        return UIImage(cgImage: croppedCGImage, scale: image.scale, orientation: image.imageOrientation)
    }
}

// MARK: - Crop Overlay
struct CropOverlay: View {
    @Binding var cropRect: CGRect
    @Binding var isAdjusting: Bool
    let imageSize: CGSize
    let containerSize: CGSize
    
    var body: some View {
        ZStack {
            // Dimmed overlay outside crop area
            Rectangle()
                .fill(Color.black.opacity(0.5))
                .mask(
                    Rectangle()
                        .fill(Color.white)
                        .overlay(
                            Rectangle()
                                .frame(
                                    width: cropRect.width * containerSize.width,
                                    height: cropRect.height * containerSize.height
                                )
                                .position(getCropCenter())
                                .blendMode(.destinationOut)
                        )
                )
            
            // Crop rectangle border
            Rectangle()
                .stroke(Color.white, lineWidth: 2)
                .frame(
                    width: cropRect.width * containerSize.width,
                    height: cropRect.height * containerSize.height
                )
                .position(getCropCenter())
            
            // Grid lines
            VStack(spacing: 0) {
                Rectangle()
                    .fill(Color.white.opacity(0.5))
                    .frame(height: 1)
                Rectangle()
                    .fill(Color.clear)
                    .frame(height: (cropRect.height * containerSize.height) / 3 - 1)
                Rectangle()
                    .fill(Color.white.opacity(0.5))
                    .frame(height: 1)
                Rectangle()
                    .fill(Color.clear)
                    .frame(height: (cropRect.height * containerSize.height) / 3 - 1)
                Rectangle()
                    .fill(Color.white.opacity(0.5))
                    .frame(height: 1)
            }
            .frame(
                width: cropRect.width * containerSize.width,
                height: cropRect.height * containerSize.height
            )
            .position(getCropCenter())
            
            HStack(spacing: 0) {
                Rectangle()
                    .fill(Color.white.opacity(0.5))
                    .frame(width: 1)
                Rectangle()
                    .fill(Color.clear)
                    .frame(width: (cropRect.width * containerSize.width) / 3 - 1)
                Rectangle()
                    .fill(Color.white.opacity(0.5))
                    .frame(width: 1)
                Rectangle()
                    .fill(Color.clear)
                    .frame(width: (cropRect.width * containerSize.width) / 3 - 1)
                Rectangle()
                    .fill(Color.white.opacity(0.5))
                    .frame(width: 1)
            }
            .frame(
                width: cropRect.width * containerSize.width,
                height: cropRect.height * containerSize.height
            )
            .position(getCropCenter())
            
            // Corner handles
            ForEach(0..<4, id: \.self) { corner in
                Circle()
                    .fill(Color.white)
                    .frame(width: 24, height: 24)
                    .overlay(
                        Circle()
                            .stroke(Constants.Colors.primaryPurple, lineWidth: 2)
                    )
                    .position(getCornerPosition(corner: corner))
                    .gesture(
                        DragGesture()
                            .onChanged { value in
                                isAdjusting = true
                                updateCropRect(corner: corner, dragValue: value)
                            }
                            .onEnded { _ in
                                isAdjusting = false
                                let impact = UIImpactFeedbackGenerator(style: .light)
                                impact.impactOccurred()
                            }
                    )
            }
            
            // Center drag handle for moving entire crop area
            Rectangle()
                .fill(Color.clear)
                .frame(
                    width: cropRect.width * containerSize.width,
                    height: cropRect.height * containerSize.height
                )
                .position(getCropCenter())
                .gesture(
                    DragGesture()
                        .onChanged { value in
                            isAdjusting = true
                            moveCropRect(translation: value.translation)
                        }
                        .onEnded { _ in
                            isAdjusting = false
                            let impact = UIImpactFeedbackGenerator(style: .light)
                            impact.impactOccurred()
                        }
                )
        }
    }
    
    private func getCropCenter() -> CGPoint {
        return CGPoint(
            x: (cropRect.midX) * containerSize.width,
            y: (cropRect.midY) * containerSize.height
        )
    }
    
    private func getCornerPosition(corner: Int) -> CGPoint {
        let rect = CGRect(
            x: cropRect.minX * containerSize.width,
            y: cropRect.minY * containerSize.height,
            width: cropRect.width * containerSize.width,
            height: cropRect.height * containerSize.height
        )
        
        switch corner {
        case 0: return CGPoint(x: rect.minX, y: rect.minY) // Top-left
        case 1: return CGPoint(x: rect.maxX, y: rect.minY) // Top-right
        case 2: return CGPoint(x: rect.maxX, y: rect.maxY) // Bottom-right
        case 3: return CGPoint(x: rect.minX, y: rect.maxY) // Bottom-left
        default: return CGPoint.zero
        }
    }
    
    private func updateCropRect(corner: Int, dragValue: DragGesture.Value) {
        let deltaX = dragValue.translation.width / containerSize.width
        let deltaY = dragValue.translation.height / containerSize.height
        
        var newRect = cropRect
        
        switch corner {
        case 0: // Top-left
            newRect.origin.x = min(newRect.origin.x + deltaX, newRect.maxX - 0.1)
            newRect.origin.y = min(newRect.origin.y + deltaY, newRect.maxY - 0.1)
            newRect.size.width = max(0.1, newRect.size.width - deltaX)
            newRect.size.height = max(0.1, newRect.size.height - deltaY)
        case 1: // Top-right
            newRect.origin.y = min(newRect.origin.y + deltaY, newRect.maxY - 0.1)
            newRect.size.width = max(0.1, min(newRect.size.width + deltaX, 1.0 - newRect.origin.x))
            newRect.size.height = max(0.1, newRect.size.height - deltaY)
        case 2: // Bottom-right
            newRect.size.width = max(0.1, min(newRect.size.width + deltaX, 1.0 - newRect.origin.x))
            newRect.size.height = max(0.1, min(newRect.size.height + deltaY, 1.0 - newRect.origin.y))
        case 3: // Bottom-left
            newRect.origin.x = min(newRect.origin.x + deltaX, newRect.maxX - 0.1)
            newRect.size.width = max(0.1, newRect.size.width - deltaX)
            newRect.size.height = max(0.1, min(newRect.size.height + deltaY, 1.0 - newRect.origin.y))
        default:
            break
        }
        
        // Ensure bounds stay within 0...1
        newRect.origin.x = max(0, min(newRect.origin.x, 1.0 - newRect.size.width))
        newRect.origin.y = max(0, min(newRect.origin.y, 1.0 - newRect.size.height))
        newRect.size.width = max(0.1, min(newRect.size.width, 1.0 - newRect.origin.x))
        newRect.size.height = max(0.1, min(newRect.size.height, 1.0 - newRect.origin.y))
        
        cropRect = newRect
    }
    
    private func moveCropRect(translation: CGSize) {
        let deltaX = translation.width / containerSize.width
        let deltaY = translation.height / containerSize.height
        
        var newRect = cropRect
        newRect.origin.x += deltaX
        newRect.origin.y += deltaY
        
        // Keep within bounds
        newRect.origin.x = max(0, min(newRect.origin.x, 1.0 - newRect.size.width))
        newRect.origin.y = max(0, min(newRect.origin.y, 1.0 - newRect.size.height))
        
        cropRect = newRect
    }
}

// MARK: - Filter View
struct FilterView: View {
    @Binding var document: CapturedDocument
    @Environment(\.presentationMode) var presentationMode
    @State private var selectedFilter: DocumentFilter = .none
    @State private var previewImage: UIImage
    @State private var originalImage: UIImage
    @State private var isApplyingFilter = false
    
    init(document: Binding<CapturedDocument>) {
        self._document = document
        let originalImg = document.wrappedValue.processedImage
        self._previewImage = State(initialValue: originalImg)
        self._originalImage = State(initialValue: originalImg)
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.black.ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Image preview
                    ZStack {
                        Image(uiImage: previewImage)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(maxHeight: 400)
                            .padding()
                        
                        // Loading overlay
                        if isApplyingFilter {
                            ZStack {
                                Color.black.opacity(0.3)
                                
                                VStack(spacing: 8) {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                        .scaleEffect(1.2)
                                    
                                    Text("Applying Filter...")
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundColor(.white)
                                }
                                .padding(16)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color.black.opacity(0.6))
                                )
                            }
                        }
                    }
                    .frame(maxHeight: .infinity)
                    .background(Color.black)
                    
                    // Filter options
                    VStack(spacing: 16) {
                        Text("Choose Filter")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(.top, 20)
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 16) {
                                ForEach(DocumentFilter.allCases, id: \.self) { filter in
                                    FilterOptionView(
                                        filter: filter,
                                        isSelected: selectedFilter == filter,
                                        previewImage: originalImage
                                    ) {
                                        selectFilter(filter)
                                    }
                                }
                            }
                            .padding(.horizontal, 20)
                        }
                        .frame(height: 120)
                    }
                    .padding(.bottom, 20)
                    .background(
                        Rectangle()
                            .fill(.ultraThinMaterial)
                            .frame(height: 180)
                    )
                }
            }
            .navigationTitle("Filters")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(
                leading: Button("Cancel") {
                    presentationMode.wrappedValue.dismiss()
                },
                trailing: Button("Apply") {
                    applySelectedFilter()
                    presentationMode.wrappedValue.dismiss()
                }
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(Constants.Colors.primaryPurple)
            )
        }
        .preferredColorScheme(.dark)
        .onAppear {
            selectedFilter = document.currentFilter
        }
    }
    
    private func selectFilter(_ filter: DocumentFilter) {
        let impact = UIImpactFeedbackGenerator(style: .light)
        impact.impactOccurred()
        
        selectedFilter = filter
        applyFilterPreview(filter)
    }
    
    private func applyFilterPreview(_ filter: DocumentFilter) {
        isApplyingFilter = true
        
        DispatchQueue.global(qos: .userInitiated).async {
            let filteredImage = self.applyFilter(filter, to: self.originalImage)
            
            DispatchQueue.main.async {
                withAnimation(.easeOut(duration: 0.3)) {
                    self.previewImage = filteredImage
                    self.isApplyingFilter = false
                }
            }
        }
    }
    
    private func applySelectedFilter() {
        let impact = UINotificationFeedbackGenerator()
        impact.notificationOccurred(.success)
        
        document.currentFilter = selectedFilter
        document.processedImage = previewImage
    }
    
    private func applyFilter(_ filter: DocumentFilter, to image: UIImage) -> UIImage {
        guard let cgImage = image.cgImage else { return image }
        
        let context = CIContext()
        let ciImage = CIImage(cgImage: cgImage)
        
        var outputImage: CIImage = ciImage
        
        switch filter {
        case .none:
            return image
            
        case .blackWhite:
            // Convert to black and white with high contrast
            if let bwFilter = CIFilter(name: "CIColorMonochrome") {
                bwFilter.setValue(ciImage, forKey: kCIInputImageKey)
                bwFilter.setValue(CIColor.white, forKey: kCIInputColorKey)
                bwFilter.setValue(1.0, forKey: kCIInputIntensityKey)
                
                if let bwOutput = bwFilter.outputImage,
                   let contrastFilter = CIFilter(name: "CIColorControls") {
                    contrastFilter.setValue(bwOutput, forKey: kCIInputImageKey)
                    contrastFilter.setValue(1.5, forKey: kCIInputContrastKey)
                    contrastFilter.setValue(0.1, forKey: kCIInputBrightnessKey)
                    
                    if let finalOutput = contrastFilter.outputImage {
                        outputImage = finalOutput
                    }
                }
            }
            
        case .grayscale:
            // Simple grayscale conversion
            if let filter = CIFilter(name: "CIColorMonochrome") {
                filter.setValue(ciImage, forKey: kCIInputImageKey)
                filter.setValue(CIColor.gray, forKey: kCIInputColorKey)
                filter.setValue(1.0, forKey: kCIInputIntensityKey)
                
                if let output = filter.outputImage {
                    outputImage = output
                }
            }
            
        case .color:
            // Enhanced color with increased saturation and contrast
            if let filter = CIFilter(name: "CIColorControls") {
                filter.setValue(ciImage, forKey: kCIInputImageKey)
                filter.setValue(1.3, forKey: kCIInputSaturationKey)
                filter.setValue(1.2, forKey: kCIInputContrastKey)
                filter.setValue(0.05, forKey: kCIInputBrightnessKey)
                
                if let output = filter.outputImage {
                    outputImage = output
                }
            }
            
        case .vintage:
            // Vintage effect with sepia tone and vignette
            if let sepiaFilter = CIFilter(name: "CISepiaTone") {
                sepiaFilter.setValue(ciImage, forKey: kCIInputImageKey)
                sepiaFilter.setValue(0.8, forKey: kCIInputIntensityKey)
                
                if let sepiaOutput = sepiaFilter.outputImage,
                   let vignetteFilter = CIFilter(name: "CIVignette") {
                    vignetteFilter.setValue(sepiaOutput, forKey: kCIInputImageKey)
                    vignetteFilter.setValue(1.5, forKey: kCIInputIntensityKey)
                    vignetteFilter.setValue(2.0, forKey: kCIInputRadiusKey)
                    
                    if let finalOutput = vignetteFilter.outputImage {
                        outputImage = finalOutput
                    }
                }
            }
            
        case .vivid:
            // Vivid colors with increased vibrancy
            if let vibrancyFilter = CIFilter(name: "CIVibrance") {
                vibrancyFilter.setValue(ciImage, forKey: kCIInputImageKey)
                vibrancyFilter.setValue(1.0, forKey: kCIInputAmountKey)
                
                if let vibrancyOutput = vibrancyFilter.outputImage,
                   let contrastFilter = CIFilter(name: "CIColorControls") {
                    contrastFilter.setValue(vibrancyOutput, forKey: kCIInputImageKey)
                    contrastFilter.setValue(1.4, forKey: kCIInputContrastKey)
                    contrastFilter.setValue(1.2, forKey: kCIInputSaturationKey)
                    contrastFilter.setValue(0.1, forKey: kCIInputBrightnessKey)
                    
                    if let finalOutput = contrastFilter.outputImage {
                        outputImage = finalOutput
                    }
                }
            }
        }
        
        // Convert back to UIImage
        let extent = outputImage.extent
        if let cgOutput = context.createCGImage(outputImage, from: extent) {
            return UIImage(cgImage: cgOutput, scale: image.scale, orientation: image.imageOrientation)
        }
        
        return image
    }
}

struct FilterOptionView: View {
    let filter: DocumentFilter
    let isSelected: Bool
    let previewImage: UIImage
    let onTap: () -> Void
    @State private var filteredPreview: UIImage?
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 8) {
                ZStack {
                    // Preview image with filter applied
                    if let preview = filteredPreview {
                        Image(uiImage: preview)
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: 60, height: 60)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    } else {
                        // Fallback to icon while loading
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.gray.opacity(0.3))
                            .frame(width: 60, height: 60)
                            .overlay(
                                Image(systemName: filter.systemImage)
                                    .font(.system(size: 20, weight: .medium))
                                    .foregroundColor(.gray)
                            )
                    }
                    
                    // Selection border
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(
                            isSelected ? Constants.Colors.primaryPurple : Color.gray.opacity(0.3),
                            lineWidth: isSelected ? 3 : 1
                        )
                        .frame(width: 60, height: 60)
                    
                    // Special overlay for "None" filter
                    if filter == .none && filteredPreview != nil {
                        VStack {
                            Spacer()
                            Text("Original")
                                .font(.system(size: 8, weight: .bold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 4)
                                .padding(.vertical, 2)
                                .background(
                                    Rectangle()
                                        .fill(Color.black.opacity(0.7))
                                )
                        }
                        .frame(width: 60, height: 60)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                }
                
                Text(filter.displayName)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(isSelected ? Constants.Colors.primaryPurple : .gray)
                    .lineLimit(1)
            }
        }
        .scaleEffect(isSelected ? 1.05 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
        .onAppear {
            generatePreview()
        }
    }
    
    private func generatePreview() {
        DispatchQueue.global(qos: .background).async {
            let preview = createFilterPreview(filter, image: previewImage)
            DispatchQueue.main.async {
                self.filteredPreview = preview
            }
        }
    }
    
    private func createFilterPreview(_ filter: DocumentFilter, image: UIImage) -> UIImage {
        // Create a smaller version for preview
        let targetSize = CGSize(width: 120, height: 120)
        let scaledImage = image.resized(to: targetSize) ?? image
        
        guard let cgImage = scaledImage.cgImage else { return scaledImage }
        
        let context = CIContext()
        let ciImage = CIImage(cgImage: cgImage)
        
        var outputImage: CIImage = ciImage
        
        switch filter {
        case .none:
            return scaledImage
            
        case .blackWhite:
            if let bwFilter = CIFilter(name: "CIColorMonochrome") {
                bwFilter.setValue(ciImage, forKey: kCIInputImageKey)
                bwFilter.setValue(CIColor.white, forKey: kCIInputColorKey)
                bwFilter.setValue(1.0, forKey: kCIInputIntensityKey)
                
                if let bwOutput = bwFilter.outputImage,
                   let contrastFilter = CIFilter(name: "CIColorControls") {
                    contrastFilter.setValue(bwOutput, forKey: kCIInputImageKey)
                    contrastFilter.setValue(1.5, forKey: kCIInputContrastKey)
                    contrastFilter.setValue(0.1, forKey: kCIInputBrightnessKey)
                    
                    if let finalOutput = contrastFilter.outputImage {
                        outputImage = finalOutput
                    }
                }
            }
            
        case .grayscale:
            if let filter = CIFilter(name: "CIColorMonochrome") {
                filter.setValue(ciImage, forKey: kCIInputImageKey)
                filter.setValue(CIColor.gray, forKey: kCIInputColorKey)
                filter.setValue(1.0, forKey: kCIInputIntensityKey)
                
                if let output = filter.outputImage {
                    outputImage = output
                }
            }
            
        case .color:
            if let filter = CIFilter(name: "CIColorControls") {
                filter.setValue(ciImage, forKey: kCIInputImageKey)
                filter.setValue(1.3, forKey: kCIInputSaturationKey)
                filter.setValue(1.2, forKey: kCIInputContrastKey)
                filter.setValue(0.05, forKey: kCIInputBrightnessKey)
                
                if let output = filter.outputImage {
                    outputImage = output
                }
            }
            
        case .vintage:
            if let sepiaFilter = CIFilter(name: "CISepiaTone") {
                sepiaFilter.setValue(ciImage, forKey: kCIInputImageKey)
                sepiaFilter.setValue(0.8, forKey: kCIInputIntensityKey)
                
                if let output = sepiaFilter.outputImage {
                    outputImage = output
                }
            }
            
        case .vivid:
            if let filter = CIFilter(name: "CIColorControls") {
                filter.setValue(ciImage, forKey: kCIInputImageKey)
                filter.setValue(1.4, forKey: kCIInputContrastKey)
                filter.setValue(1.3, forKey: kCIInputSaturationKey)
                filter.setValue(0.1, forKey: kCIInputBrightnessKey)
                
                if let output = filter.outputImage {
                    outputImage = output
                }
            }
        }
        
        // Convert back to UIImage
        let extent = outputImage.extent
        if let cgOutput = context.createCGImage(outputImage, from: extent) {
            return UIImage(cgImage: cgOutput, scale: scaledImage.scale, orientation: scaledImage.imageOrientation)
        }
        
        return scaledImage
    }
}

// MARK: - UIImage Extension
extension UIImage {
    func resized(to targetSize: CGSize) -> UIImage? {
        let renderer = UIGraphicsImageRenderer(size: targetSize)
        return renderer.image { _ in
            self.draw(in: CGRect(origin: .zero, size: targetSize))
        }
    }
}

// MARK: - Resize View
struct ResizeView: View {
    @Binding var document: CapturedDocument
    @Environment(\.presentationMode) var presentationMode
    @State private var selectedSize: ResizeOption = .original
    @State private var customWidth: String = ""
    @State private var customHeight: String = ""
    @State private var maintainAspectRatio: Bool = true
    @State private var previewImage: UIImage
    @State private var isResizing = false
    @State private var originalImage: UIImage
    
    init(document: Binding<CapturedDocument>) {
        self._document = document
        let originalImg = document.wrappedValue.processedImage
        self._previewImage = State(initialValue: originalImg)
        self._originalImage = State(initialValue: originalImg)
        self._customWidth = State(initialValue: String(Int(originalImg.size.width)))
        self._customHeight = State(initialValue: String(Int(originalImg.size.height)))
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.black.ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Image preview with size info
                    ZStack {
                        VStack(spacing: 16) {
                            Image(uiImage: previewImage)
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(maxHeight: 300)
                                .padding()
                            
                            // Current size info
                            VStack(spacing: 8) {
                                Text("Preview Size")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(.gray)
                                
                                HStack(spacing: 16) {
                                    VStack(spacing: 4) {
                                        Text("Width")
                                            .font(.system(size: 12, weight: .medium))
                                            .foregroundColor(.gray)
                                        Text("\(Int(previewImage.size.width))")
                                            .font(.system(size: 16, weight: .semibold))
                                            .foregroundColor(.white)
                                    }
                                    
                                    Text("×")
                                        .font(.system(size: 16, weight: .medium))
                                        .foregroundColor(.gray)
                                    
                                    VStack(spacing: 4) {
                                        Text("Height")
                                            .font(.system(size: 12, weight: .medium))
                                            .foregroundColor(.gray)
                                        Text("\(Int(previewImage.size.height))")
                                            .font(.system(size: 16, weight: .semibold))
                                            .foregroundColor(.white)
                                    }
                                }
                                
                                Text("File Size: \(estimatedFileSize())")
                                    .font(.system(size: 12, weight: .regular))
                                    .foregroundColor(.gray)
                            }
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.white.opacity(0.1))
                            )
                        }
                        
                        // Loading overlay
                        if isResizing {
                            ZStack {
                                Color.black.opacity(0.3)
                                
                                VStack(spacing: 8) {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                        .scaleEffect(1.2)
                                    
                                    Text("Resizing...")
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundColor(.white)
                                }
                                .padding(16)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color.black.opacity(0.6))
                                )
                            }
                        }
                    }
                    .frame(maxHeight: .infinity)
                    .background(Color.black)
                    
                    // Size options (simplified for now)
                    VStack(spacing: 20) {
                        Text("Choose Size")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(.top, 20)
                        
                        ScrollView {
                            VStack(spacing: 12) {
                                ForEach(ResizeOption.allCases, id: \.self) { option in
                                    ResizeOptionView(
                                        option: option,
                                        originalSize: originalImage.size,
                                        isSelected: selectedSize == option
                                    ) {
                                        selectResizeOption(option)
                                    }
                                }
                            }
                        }
                        .frame(maxHeight: 200)
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)
                    .background(
                        Rectangle()
                            .fill(.ultraThinMaterial)
                            .frame(height: 280)
                    )
                }
            }
            .navigationTitle("Resize")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(
                leading: Button("Cancel") {
                    presentationMode.wrappedValue.dismiss()
                },
                trailing: Button("Apply") {
                    applyResize()
                    presentationMode.wrappedValue.dismiss()
                }
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(Constants.Colors.primaryPurple)
            )
        }
        .preferredColorScheme(.dark)
    }
    
    private func selectResizeOption(_ option: ResizeOption) {
        let impact = UIImpactFeedbackGenerator(style: .light)
        impact.impactOccurred()
        
        selectedSize = option
        applyPresetResize(option)
    }
    
    private func applyPresetResize(_ option: ResizeOption) {
        isResizing = true
        
        DispatchQueue.global(qos: .userInitiated).async {
            let resizedImage = self.resizeImage(self.originalImage, to: option)
            
            DispatchQueue.main.async {
                withAnimation(.easeOut(duration: 0.3)) {
                    self.previewImage = resizedImage
                    self.isResizing = false
                }
            }
        }
    }
    
    private func applyResize() {
        let impact = UINotificationFeedbackGenerator()
        impact.notificationOccurred(.success)
        
        document.processedImage = previewImage
        print("Applied resize: \(Int(previewImage.size.width)) × \(Int(previewImage.size.height))")
    }
    
    private func resizeImage(_ image: UIImage, to option: ResizeOption) -> UIImage {
        let targetSize = option.targetSize(for: image.size)
        return resizeImageToSize(image, targetSize: targetSize)
    }
    
    private func resizeImageToSize(_ image: UIImage, targetSize: CGSize) -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: targetSize)
        return renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: targetSize))
        }
    }
    
    private func estimatedFileSize() -> String {
        let width = previewImage.size.width
        let height = previewImage.size.height
        let pixels = width * height
        
        // Estimate JPEG file size (rough calculation)
        let bytesPerPixel: Double = 0.5 // JPEG compression ratio
        let estimatedBytes = pixels * bytesPerPixel
        
        if estimatedBytes < 1024 {
            return "\(Int(estimatedBytes)) B"
        } else if estimatedBytes < 1024 * 1024 {
            return String(format: "%.1f KB", estimatedBytes / 1024)
        } else {
            return String(format: "%.1f MB", estimatedBytes / (1024 * 1024))
        }
    }
}

// MARK: - Resize Option Enum
enum ResizeOption: String, CaseIterable {
    case original = "Original"
    case large = "Large"
    case medium = "Medium" 
    case small = "Small"
    case thumbnail = "Thumbnail"
    case custom = "Custom"
    
    var description: String {
        switch self {
        case .original:
            return "Keep original size"
        case .large:
            return "2048 × 1536 (3.1 MP)"
        case .medium:
            return "1024 × 768 (0.8 MP)"
        case .small:
            return "512 × 384 (0.2 MP)"
        case .thumbnail:
            return "256 × 192 (0.05 MP)"
        case .custom:
            return "Set custom dimensions"
        }
    }
    
    var systemImage: String {
        switch self {
        case .original:
            return "photo"
        case .large:
            return "photo.fill"
        case .medium:
            return "photo.on.rectangle"
        case .small:
            return "photo.on.rectangle.angled"
        case .thumbnail:
            return "photo.artframe"
        case .custom:
            return "slider.horizontal.3"
        }
    }
    
    func targetSize(for originalSize: CGSize) -> CGSize {
        switch self {
        case .original:
            return originalSize
        case .large:
            return scaleToFit(originalSize, maxSize: CGSize(width: 2048, height: 1536))
        case .medium:
            return scaleToFit(originalSize, maxSize: CGSize(width: 1024, height: 768))
        case .small:
            return scaleToFit(originalSize, maxSize: CGSize(width: 512, height: 384))
        case .thumbnail:
            return scaleToFit(originalSize, maxSize: CGSize(width: 256, height: 192))
        case .custom:
            return originalSize // Custom size handled separately
        }
    }
    
    private func scaleToFit(_ size: CGSize, maxSize: CGSize) -> CGSize {
        let aspectRatio = size.width / size.height
        let maxAspectRatio = maxSize.width / maxSize.height
        
        if aspectRatio > maxAspectRatio {
            // Width is the limiting factor
            return CGSize(width: maxSize.width, height: maxSize.width / aspectRatio)
        } else {
            // Height is the limiting factor
            return CGSize(width: maxSize.height * aspectRatio, height: maxSize.height)
        }
    }
}

// MARK: - Resize Option View
struct ResizeOptionView: View {
    let option: ResizeOption
    let originalSize: CGSize
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {
                // Icon
                ZStack {
                    Circle()
                        .fill(isSelected ? Constants.Colors.primaryPurple.opacity(0.2) : Color.gray.opacity(0.1))
                        .frame(width: 48, height: 48)
                    
                    Image(systemName: option.systemImage)
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(isSelected ? Constants.Colors.primaryPurple : .gray)
                }
                
                // Info
                VStack(alignment: .leading, spacing: 4) {
                    Text(option.rawValue)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                    
                    Text(option.description)
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                    
                    if option != .original && option != .custom {
                        let targetSize = option.targetSize(for: originalSize)
                        Text("→ \(Int(targetSize.width)) × \(Int(targetSize.height))")
                            .font(.system(size: 12))
                            .foregroundColor(Constants.Colors.primaryPurple)
                    }
                }
                
                Spacer()
                
                // Selection indicator
                ZStack {
                    Circle()
                        .stroke(isSelected ? Constants.Colors.primaryPurple : Color.gray, lineWidth: 2)
                        .frame(width: 20, height: 20)
                    
                    if isSelected {
                        Circle()
                            .fill(Constants.Colors.primaryPurple)
                            .frame(width: 12, height: 12)
                    }
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? Constants.Colors.primaryPurple.opacity(0.1) : Color.white.opacity(0.05))
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    PostCaptureView(document: CapturedDocument(image: UIImage(systemName: "photo")!)) {
        // Dismiss action
    }
}
