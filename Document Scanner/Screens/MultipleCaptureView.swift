//
//  MultipleCaptureView.swift
//  Document Scanner
//
//  Created by Jigar on 30/08/25.
//

import SwiftUI
import UIKit

struct MultipleCaptureView: View {
    @ObservedObject var cameraController: CameraController
    @StateObject private var fileManager = FileManager_Custom()
    @State private var showingImageEditor = false
    @State private var selectedImageIndex: Int?
    @State private var showingPDFOptions = false
    @State private var showingPDFGenerator = false
    @State private var pdfOptions = PDFGenerationOptions()
    @StateObject private var pdfGenerator = PDFGenerator()
    @State private var generatedPDFURL: URL?
    @State private var showingShareSheet = false
    @State private var showingSuccessAlert = false
    @State private var savedFileName = ""
    
    let onDismiss: () -> Void
    
    private var hasEditedImages: Bool {
        return cameraController.multipleCaptureSession.capturedImages.contains { imageItem in
            imageItem.isAutoProcessed || imageItem.hasWatermark || imageItem.appliedFilter != .none || imageItem.cropRect != nil
        }
    }
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                headerView
                
                // Images grid
                imagesGridView
                
                // Action buttons
                actionButtonsView
            }
        }
        .preferredColorScheme(.dark)
        .sheet(isPresented: $showingImageEditor) {
            if let index = selectedImageIndex {
                ImageEditorView(
                    imageItem: $cameraController.multipleCaptureSession.capturedImages[index],
                    selectedImageIndex: index,
                    onSave: {
                        print("✅ ImageEditorView - Save button tapped")
                        showingImageEditor = false
                        selectedImageIndex = nil
                    },
                    onCancel: {
                        print("❌ ImageEditorView - Cancel button tapped")
                        showingImageEditor = false
                        selectedImageIndex = nil
                    }
                )
                .onAppear {
                    print("📱 ImageEditorView appeared for index: \(index)")
                    print("📸 Image data available: \(cameraController.multipleCaptureSession.capturedImages[index].processedImage != nil)")
                }
            } else {
                // Fallback view if no index is selected
                VStack {
                    Text("No image selected")
                        .foregroundColor(.white)
                    Button("Close") {
                        showingImageEditor = false
                    }
                    .foregroundColor(.blue)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.black)
            }
        }
        .sheet(isPresented: $showingPDFOptions) {
            PDFOptionsView(options: $pdfOptions) {
                showingPDFOptions = false
                showingPDFGenerator = true
            }
        }
        .sheet(isPresented: $showingPDFGenerator) {
            PDFGeneratorView(
                images: cameraController.multipleCaptureSession.capturedImages,
                options: pdfOptions,
                pdfGenerator: pdfGenerator
            ) { pdfURL in
                generatedPDFURL = pdfURL
                showingPDFGenerator = false
                if let url = pdfURL {
                    // Save PDF to app file system
                    savePDFToApp(pdfURL: url)
                }
            }
        }
        .sheet(isPresented: $showingShareSheet) {
            if let pdfURL = generatedPDFURL {
                ShareSheet(items: [pdfURL])
            }
        }
        .alert("PDF Saved Successfully!", isPresented: $showingSuccessAlert) {
            Button("View in Files") {
                // Navigate to files tab or show file viewer
                onDismiss()
            }
            Button("Share PDF") {
                if let pdfURL = generatedPDFURL {
                    showingShareSheet = true
                }
            }
            Button("OK") { }
        } message: {
            Text("Your PDF '\(savedFileName)' has been saved to the app and is now available in your Files tab.")
        }
    }
    
    // MARK: - Header
    private var headerView: some View {
        HStack {
            Button("Cancel") {
                cameraController.clearMultipleCapture()
                onDismiss()
            }
            .font(.system(size: 16, weight: .medium))
            .foregroundColor(.white)
            
            Spacer()
            
            VStack(spacing: 4) {
                Text("Multiple Capture")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                
                Text("\(cameraController.multipleCaptureSession.imageCount) images")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            Button("Done") {
                if cameraController.multipleCaptureSession.imageCount > 0 {
                    showingPDFOptions = true
                }
            }
            .font(.system(size: 16, weight: .semibold))
            .foregroundColor(cameraController.multipleCaptureSession.imageCount > 0 ? .blue : .gray)
            .disabled(cameraController.multipleCaptureSession.imageCount == 0)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
    }
    
    // MARK: - Images Grid
    private var imagesGridView: some View {
        ScrollView {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 2), spacing: 12) {
                    ForEach(Array(cameraController.multipleCaptureSession.capturedImages.enumerated()), id: \.element.id) { index, imageItem in
                    ImageThumbnailView(
                        imageItem: imageItem,
                        index: index,
                        onTap: {
                            print("🖱️ Edit button tapped for image at index: \(index)")
                            print("📸 Image data: \(imageItem.processedImage != nil)")
                            selectedImageIndex = index
                            showingImageEditor = true
                        },
                        onDelete: {
                            cameraController.multipleCaptureSession.removeImage(at: index)
                        }
                    )
                }
            }
            .padding(.horizontal, 20)
        }
        .frame(maxHeight: .infinity)
    }
    
    // MARK: - Action Buttons
    private var actionButtonsView: some View {
        VStack(spacing: 16) {
            // Primary actions
            HStack(spacing: 20) {
                Button(action: {
                    cameraController.capturePhoto()
                }) {
                    HStack(spacing: 8) {
                        Image(systemName: "camera.fill")
                            .font(.system(size: 18, weight: .medium))
                        Text("Capture")
                            .font(.system(size: 16, weight: .semibold))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 25)
                            .fill(Constants.Colors.primaryPurple)
                    )
                }
                
                Button(action: {
                    if cameraController.multipleCaptureSession.imageCount > 0 {
                        showingPDFOptions = true
                    }
                }) {
                    HStack(spacing: 8) {
                        Image(systemName: "doc.text.fill")
                            .font(.system(size: 18, weight: .medium))
                        Text("Save as PDF")
                            .font(.system(size: 16, weight: .semibold))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 25)
                            .fill(cameraController.multipleCaptureSession.imageCount > 0 ? Constants.Colors.accentBlue : Color.gray)
                    )
                }
                .disabled(cameraController.multipleCaptureSession.imageCount == 0)
            }
            
            // Secondary actions
            HStack(spacing: 20) {
                Button(action: {
                    cameraController.clearMultipleCapture()
                }) {
                    HStack(spacing: 8) {
                        Image(systemName: "trash")
                            .font(.system(size: 16, weight: .medium))
                        Text("Clear All")
                            .font(.system(size: 14, weight: .medium))
                    }
                    .foregroundColor(.red)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color.red.opacity(0.1))
                    )
                }
                .disabled(cameraController.multipleCaptureSession.imageCount == 0)
                
                // Quick save button if there are edited images
                if hasEditedImages {
                    Button(action: {
                        showingPDFOptions = true
                    }) {
                        HStack(spacing: 8) {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 16, weight: .medium))
                            Text("Save All")
                                .font(.system(size: 14, weight: .medium))
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 10)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Constants.Colors.accentGreen)
                        )
                    }
                }
                
                Spacer()
                
                Button(action: {
                    onDismiss()
                }) {
                    HStack(spacing: 8) {
                        Image(systemName: "arrow.left")
                            .font(.system(size: 16, weight: .medium))
                        Text("Back to Camera")
                            .font(.system(size: 14, weight: .medium))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color.white.opacity(0.1))
                    )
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
    
    // MARK: - Helper Methods
    private func savePDFToApp(pdfURL: URL) {
        // Create SavedFile from PDF
        if let savedFile = fileManager.createFileFromPDF(
            url: pdfURL,
            name: pdfOptions.fileName
        ) {
            // Save to file manager
            fileManager.saveFile(savedFile)
            
            // Update state for success alert
            savedFileName = savedFile.displayName
            
            // Show success alert
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                showingSuccessAlert = true
            }
            
            // Provide haptic feedback
            let impact = UINotificationFeedbackGenerator()
            impact.notificationOccurred(.success)
            
            print("✅ PDF saved successfully: \(savedFile.displayName)")
        } else {
            print("❌ Failed to save PDF to app file system")
        }
    }
}

// MARK: - Image Thumbnail View
struct ImageThumbnailView: View {
    let imageItem: CapturedImageItem
    let index: Int
    let onTap: () -> Void
    let onDelete: () -> Void
    
    @State private var showingDeleteAlert = false
    
    var body: some View {
        Button(action: onTap) {
            ZStack {
                // Image
                Image(uiImage: imageItem.processedImage)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(height: 150)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                
                // Overlay
                VStack {
                    HStack {
                        // Page number
                        Text("\(index + 1)")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(Color.black.opacity(0.7))
                            )
                        
                        Spacer()
                        
                        // Edit button
                        Button(action: onTap) {
                            Image(systemName: "pencil.circle.fill")
                                .font(.system(size: 20))
                                .foregroundColor(.blue)
                                .background(
                                    Circle()
                                        .fill(Color.white)
                                        .frame(width: 16, height: 16)
                                )
                        }
                        
                        // Delete button
                        Button(action: {
                            showingDeleteAlert = true
                        }) {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 20))
                                .foregroundColor(.red)
                                .background(
                                    Circle()
                                        .fill(Color.white)
                                        .frame(width: 16, height: 16)
                                )
                        }
                    }
                    
                    Spacer()
                    
                    // Processing indicators
                    HStack {
                        if imageItem.isAutoProcessed {
                            Image(systemName: "wand.and.stars")
                                .font(.system(size: 12))
                                .foregroundColor(.yellow)
                        }
                        
                        if imageItem.hasWatermark {
                            Image(systemName: "photo.badge.plus")
                                .font(.system(size: 12))
                                .foregroundColor(.blue)
                        }
                        
                        Spacer()
                    }
                }
                .padding(8)
            }
        }
        .buttonStyle(PlainButtonStyle())
        .alert("Delete Image", isPresented: $showingDeleteAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                onDelete()
            }
        } message: {
            Text("Are you sure you want to delete this image?")
        }
    }
}

// MARK: - Image Editor View
struct ImageEditorView: View {
    @Binding var imageItem: CapturedImageItem
    @State private var showingCropView = false
    @State private var showingFilterView = false
    @State private var showingResizeView = false
    @State private var showingWatermarkView = false
    @State private var isAutoProcessing = false
    
    let selectedImageIndex: Int?
    let onSave: () -> Void
    let onCancel: () -> Void
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.black.ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Debug header
                    HStack {
                        Text("Edit Image")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                        Spacer()
                        Text("Index: \(selectedImageIndex ?? -1)")
                            .font(.system(size: 14))
                            .foregroundColor(.gray)
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .background(Color.black.opacity(0.8))
                    // Image preview
                    GeometryReader { geometry in
                        ZStack {
                            Image(uiImage: imageItem.processedImage)
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(maxWidth: geometry.size.width, maxHeight: geometry.size.height)
                                .clipped()
                            
                            // Processing indicator
                            if isAutoProcessing {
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
                    }
                    
                    // Action buttons - Primary row
                    HStack(spacing: 16) {
                        ImageActionButton(
                            title: "Auto",
                            icon: "wand.and.stars",
                            color: Constants.Colors.primaryPurple
                        ) {
                            performAutoProcessing()
                        }
                        
                        ImageActionButton(
                            title: "Retake",
                            icon: "camera.rotate",
                            color: Constants.Colors.accentOrange
                        ) {
                            onCancel()
                        }
                        
                        ImageActionButton(
                            title: "Crop",
                            icon: "crop",
                            color: Constants.Colors.accentBlue
                        ) {
                            showingCropView = true
                        }
                    }
                    
                    // Action buttons - Secondary row
                    HStack(spacing: 16) {
                        ImageActionButton(
                            title: "Filter",
                            icon: "camera.filters",
                            color: Constants.Colors.accentPink
                        ) {
                            showingFilterView = true
                        }
                        
                        ImageActionButton(
                            title: "Resize",
                            icon: "arrow.up.left.and.arrow.down.right",
                            color: Constants.Colors.secondaryPurple
                        ) {
                            showingResizeView = true
                        }
                        
                        ImageActionButton(
                            title: "Watermark",
                            icon: "photo.badge.plus",
                            color: Constants.Colors.accentBlue
                        ) {
                            showingWatermarkView = true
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
            }
            .navigationTitle("Edit Image")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(
                leading: Button("Cancel") {
                    onCancel()
                },
                trailing: Button("Save") {
                    onSave()
                }
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(Constants.Colors.primaryPurple)
            )
        }
        .preferredColorScheme(.dark)
        .sheet(isPresented: $showingCropView) {
            CropView(document: Binding(
                get: { 
                    var doc = CapturedDocument(image: imageItem.processedImage)
                    doc.cropRect = imageItem.cropRect
                    return doc
                },
                set: { 
                    imageItem.processedImage = $0.processedImage
                    imageItem.cropRect = $0.cropRect
                }
            ))
        }
        .sheet(isPresented: $showingFilterView) {
            FilterView(document: Binding(
                get: { 
                    var doc = CapturedDocument(image: imageItem.processedImage)
                    doc.currentFilter = imageItem.appliedFilter
                    return doc
                },
                set: { 
                    imageItem.processedImage = $0.processedImage
                    imageItem.appliedFilter = $0.currentFilter
                }
            ))
        }
        .sheet(isPresented: $showingResizeView) {
            ResizeView(document: Binding(
                get: { CapturedDocument(image: imageItem.processedImage) },
                set: { imageItem.processedImage = $0.processedImage }
            ))
        }
        .sheet(isPresented: $showingWatermarkView) {
            WatermarkDocumentView(document: Binding(
                get: { 
                    var doc = CapturedDocument(image: imageItem.processedImage)
                    doc.watermarkConfiguration = imageItem.watermarkConfiguration
                    doc.hasWatermark = imageItem.hasWatermark
                    return doc
                },
                set: { 
                    imageItem.processedImage = $0.processedImage
                    imageItem.watermarkConfiguration = $0.watermarkConfiguration
                    imageItem.hasWatermark = $0.hasWatermark
                }
            ))
        }
    }
    
    // MARK: - Helper Methods
    private func performAutoProcessing() {
        isAutoProcessing = true
        
        // Simulate auto processing with delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            // Apply auto enhancements
            let processedImage = applyAutoEnhancements(to: imageItem.processedImage)
            imageItem.processedImage = processedImage
            imageItem.isAutoProcessed = true
            
            isAutoProcessing = false
        }
    }
    
    private func applyAutoEnhancements(to image: UIImage) -> UIImage {
        // Apply automatic enhancements like contrast, brightness, etc.
        // This is a placeholder - in a real app, you'd implement actual image processing
        return image
    }
}

// MARK: - Image Action Button
struct ImageActionButton: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                ZStack {
                    Circle()
                        .fill(color)
                        .frame(width: 56, height: 56)
                    
                    Image(systemName: icon)
                        .font(.system(size: 24, weight: .medium))
                        .foregroundColor(.white)
                }
                
                Text(title)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.white)
                    .lineLimit(1)
            }
        }
    }
}

// MARK: - PDF Options View
struct PDFOptionsView: View {
    @Binding var options: PDFGenerationOptions
    @Environment(\.presentationMode) var presentationMode
    let onGenerate: () -> Void
    
    var body: some View {
        NavigationView {
            Form {
                Section("File Name") {
                    TextField("Document name", text: $options.fileName)
                }
                
                Section("Page Size") {
                    Picker("Page Size", selection: $options.pageSize) {
                        ForEach(PDFPageSize.allCases, id: \.self) { size in
                            HStack {
                                Image(systemName: size.systemImage)
                                Text(size.rawValue)
                            }
                            .tag(size)
                        }
                    }
                    .pickerStyle(MenuPickerStyle())
                }
                
                Section("Orientation") {
                    Picker("Orientation", selection: $options.orientation) {
                        ForEach(PDFOrientation.allCases, id: \.self) { orientation in
                            HStack {
                                Image(systemName: orientation.systemImage)
                                Text(orientation.rawValue)
                            }
                            .tag(orientation)
                        }
                    }
                    .pickerStyle(SegmentedPickerStyle())
                }
                
                Section("Quality") {
                    Picker("Quality", selection: $options.quality) {
                        ForEach(PDFQuality.allCases, id: \.self) { quality in
                            HStack {
                                Image(systemName: quality.systemImage)
                                Text(quality.rawValue)
                            }
                            .tag(quality)
                        }
                    }
                    .pickerStyle(MenuPickerStyle())
                }
                
                Section("Settings") {
                    Toggle("Include Metadata", isOn: $options.includeMetadata)
                    
                    HStack {
                        Text("Margin")
                        Spacer()
                        Text("\(Int(options.margin)) pt")
                            .foregroundColor(.secondary)
                    }
                }
            }
            .navigationTitle("PDF Options")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(
                leading: Button("Cancel") {
                    presentationMode.wrappedValue.dismiss()
                },
                trailing: Button("Generate") {
                    onGenerate()
                }
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(Constants.Colors.primaryPurple)
            )
        }
    }
}

// MARK: - PDF Generator View
struct PDFGeneratorView: View {
    let images: [CapturedImageItem]
    let options: PDFGenerationOptions
    @ObservedObject var pdfGenerator: PDFGenerator
    @Environment(\.presentationMode) var presentationMode
    @State private var showSuccess = false
    let onComplete: (URL?) -> Void
    
    var body: some View {
        NavigationView {
            VStack(spacing: 30) {
                Spacer()
                
                // Progress indicator or success message
                VStack(spacing: 20) {
                    if showSuccess {
                        // Success state
                        VStack(spacing: 20) {
                            ZStack {
                                Circle()
                                    .fill(Constants.Colors.accentGreen)
                                    .frame(width: 120, height: 120)
                                
                                Image(systemName: "checkmark")
                                    .font(.system(size: 48, weight: .bold))
                                    .foregroundColor(.white)
                            }
                            
                            Text("PDF Created Successfully!")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white)
                            
                            Text("\(images.count) images saved as PDF")
                                .font(.system(size: 14))
                                .foregroundColor(.gray)
                            
                            Text("Saving to app...")
                                .font(.system(size: 12))
                                .foregroundColor(.gray)
                                .padding(.top, 4)
                        }
                    } else {
                        // Progress state
                        ZStack {
                            Circle()
                                .stroke(Color.gray.opacity(0.3), lineWidth: 8)
                                .frame(width: 120, height: 120)
                            
                            Circle()
                                .trim(from: 0, to: pdfGenerator.generationProgress)
                                .stroke(Constants.Colors.primaryPurple, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                                .frame(width: 120, height: 120)
                                .rotationEffect(.degrees(-90))
                                .animation(.easeInOut(duration: 0.5), value: pdfGenerator.generationProgress)
                            
                            Text("\(Int(pdfGenerator.generationProgress * 100))%")
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(.white)
                        }
                        
                        Text("Generating PDF...")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                        
                        Text("Processing \(images.count) images")
                            .font(.system(size: 14))
                            .foregroundColor(.gray)
                    }
                }
                
                Spacer()
                
                // Cancel button
                Button("Cancel") {
                    presentationMode.wrappedValue.dismiss()
                }
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.white)
                .padding(.horizontal, 30)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 25)
                        .fill(Color.white.opacity(0.1))
                )
            }
            .padding()
            .background(Color.black.ignoresSafeArea())
            .navigationBarHidden(true)
        }
        .preferredColorScheme(.dark)
        .onAppear {
            generatePDF()
        }
    }
    
    private func generatePDF() {
        Task {
            let pdfURL = await pdfGenerator.generatePDF(from: images, options: options)
            await MainActor.run {
                if pdfURL != nil {
                    // Show success state
                    withAnimation(.easeInOut(duration: 0.5)) {
                        showSuccess = true
                    }
                    
                    // Wait a moment then complete
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                        onComplete(pdfURL)
                    }
                } else {
                    onComplete(nil)
                }
            }
        }
    }
}

#Preview {
    MultipleCaptureView(cameraController: CameraController()) {
        // Dismiss action
    }
}
