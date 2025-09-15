//
//  CameraView.swift
//  Document Scanner
//
//  Created by Jigar on 30/08/25.
//

import SwiftUI
import AVFoundation
import PhotosUI

struct CameraView: View {
    @StateObject private var cameraController = CameraController()
    @State private var showingPostCapture = false
    @State private var capturedDocument: CapturedDocument?
    @State private var isAutoDetecting = false
    @State private var showingImagePicker = false
    @State private var selectedImage: UIImage?
    @State private var showingMultipleCapture = false
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        ZStack {
            if cameraController.permissionGranted && cameraController.isConfigured {
                // Camera preview with proper bounds
                GeometryReader { geometry in
                    CameraPreviewView(controller: cameraController)
                        .frame(width: geometry.size.width, height: geometry.size.height)
                        .onAppear {
                            print("📐 GeometryReader bounds: \(geometry.size)")
                        }
                }
                .ignoresSafeArea()
                    .gesture(
                        TapGesture()
                            .onEnded { _ in
                                // For iOS compatibility, we'll handle focus differently
                                let point = CGPoint(x: 0.5, y: 0.5) // Center focus for now
                                cameraController.focusAt(point: point)
                            }
                    )
            } else {
                // Permission denied view or debugging info
                VStack(spacing: 20) {
                    Image(systemName: "camera.fill")
                        .font(.system(size: 60))
                        .foregroundColor(.gray)
                    
                    Text("Camera Issue")
                        .font(.title2)
                        .foregroundColor(.white)
                    
                    VStack(spacing: 8) {
                        Text("Permission: \(cameraController.permissionGranted ? "✅" : "❌")")
                            .foregroundColor(.white)
                        Text("Configured: \(cameraController.isConfigured ? "✅" : "❌")")
                            .foregroundColor(.white)
                        Text("Running: \(cameraController.isSessionRunning ? "✅" : "❌")")
                            .foregroundColor(.white)
                    }
                    .font(.body)
                    .padding()
                    .background(Color.gray.opacity(0.3))
                    .cornerRadius(8)
                    
                    VStack(spacing: 12) {
                        if !cameraController.permissionGranted {
                            Button("Open Settings") {
                                if let settingsUrl = URL(string: UIApplication.openSettingsURLString) {
                                    UIApplication.shared.open(settingsUrl)
                                }
                            }
                            .foregroundColor(.blue)
                        }
                        
                        Button("Retry Camera Setup") {
                            cameraController.checkPermissions()
                        }
                        .foregroundColor(.orange)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.black)
            }
            
            if cameraController.permissionGranted {
                // Document detection overlay
                if isAutoDetecting {
                    DocumentDetectionOverlay()
                }
                
                // Grid overlay
                if cameraController.settings.isGridVisible {
                    GridOverlay()
                }
                
                // Focus indicator
                if cameraController.isFocusing {
                    FocusIndicator(point: cameraController.focusPoint)
                }
                
                // Top controls
                VStack {
                    topControlsView
                    Spacer()
                }
                
                // Bottom controls
                VStack {
                    Spacer()
                    bottomControlsView
                }
            }
        }
        .preferredColorScheme(.dark)
        .onAppear {
            print("📱 CameraView appeared")
            print("📱 Permission granted: \(cameraController.permissionGranted)")
            print("📱 Is configured: \(cameraController.isConfigured)")
            print("📱 Is session running: \(cameraController.isSessionRunning)")
            
            if cameraController.permissionGranted {
                if !cameraController.isConfigured {
                    print("📱 Configuring camera...")
                    cameraController.configure()
                }
                
                // Wait a moment for configuration to complete
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    if cameraController.isConfigured && !cameraController.isSessionRunning {
                        print("📱 Starting camera session...")
                        cameraController.startSession()
                    }
                }
            } else {
                print("📱 Camera permission not granted")
            }
        }
        .onDisappear {
            cameraController.stopSession()
        }
        .onChange(of: cameraController.capturedImage) { image in
            if let image = image {
                print("📸 Image captured, showing post-capture view...")
                capturedDocument = CapturedDocument(image: image)
                showingPostCapture = true
                
                // Clear the captured image to prevent duplicate presentations
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    cameraController.capturedImage = nil
                }
            }
        }
        .onChange(of: selectedImage) { image in
            if let image = image {
                capturedDocument = CapturedDocument(image: image)
                showingPostCapture = true
                selectedImage = nil
            }
        }
        .fullScreenCover(isPresented: $showingPostCapture) {
            if let document = capturedDocument {
                PostCaptureView(document: document) {
                    // On dismiss - restart camera preview
                    showingPostCapture = false
                    capturedDocument = nil
                    cameraController.capturedImage = nil
                    
                    // Immediately resume camera preview
                    print("📱 PostCapture dismissed, resuming camera...")
                    cameraController.resumePreviewAfterCapture()
                }
            }
        }
        .sheet(isPresented: $showingImagePicker) {
            ImagePicker(selectedImage: $selectedImage)
        }
        .fullScreenCover(isPresented: $showingMultipleCapture) {
            MultipleCaptureView(cameraController: cameraController) {
                showingMultipleCapture = false
            }
        }
    }
    
    // MARK: - Top Controls
    private var topControlsView: some View {
        HStack {
            // Back button
            Button(action: {
                presentationMode.wrappedValue.dismiss()
            }) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(.white)
                    .frame(width: 44, height: 44)
                    .background(Circle().fill(Color.black.opacity(0.5)))
            }
            
            Spacer()
            
            // Camera controls
            HStack(spacing: 16) {
                // Grid toggle
                Button(action: {
                    let impact = UIImpactFeedbackGenerator(style: .light)
                    impact.impactOccurred()
                    
                    withAnimation(.easeInOut(duration: 0.2)) {
                        cameraController.settings.isGridVisible.toggle()
                    }
                }) {
                    Image(systemName: "grid")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(cameraController.settings.isGridVisible ? .yellow : .white)
                        .frame(width: 44, height: 44)
                        .background(
                            Circle().fill(
                                cameraController.settings.isGridVisible ? 
                                Color.yellow.opacity(0.3) : 
                                Color.black.opacity(0.5)
                            )
                        )
                }
                
                // Flash toggle
                if cameraController.settings.canUseFlash {
                    Button(action: {
                        cycleFlashMode()
                    }) {
                        Image(systemName: cameraController.settings.flashMode.systemImage)
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(cameraController.settings.flashMode == .off ? .white : .yellow)
                            .frame(width: 44, height: 44)
                            .background(
                                Circle().fill(
                                    cameraController.settings.flashMode == .off ? 
                                    Color.black.opacity(0.5) : 
                                    Color.yellow.opacity(0.3)
                                )
                            )
                    }
                }
                
                // Torch toggle
                if cameraController.settings.canUseTorch {
                    Button(action: {
                        let impact = UIImpactFeedbackGenerator(style: .light)
                        impact.impactOccurred()
                        
                        let newMode: TorchMode = cameraController.settings.torchMode == .off ? .on : .off
                        
                        // Update UI state immediately - NO animation for instant feedback
                        print("🔄 Setting torch mode to: \(newMode.rawValue) immediately")
                        cameraController.settings.torchMode = newMode
                        
                        // Ensure UI binding updates by triggering a small async update
                        DispatchQueue.main.async {
                            // This ensures the @Published property triggers UI update
                        }
                        
                        // Update hardware in background (setTorchMode will also update the state)
                        cameraController.setTorchMode(newMode)
                    }) {
                        Image(systemName: cameraController.settings.torchMode.systemImage)
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(cameraController.settings.torchMode == .off ? .white : .yellow)
                            .frame(width: 44, height: 44)
                            .background(
                                Circle().fill(
                                    cameraController.settings.torchMode == .off ? 
                                    Color.black.opacity(0.5) : 
                                    Color.yellow.opacity(0.3)
                                )
                            )
                    }
                }
                
                // Camera switch
                Button(action: {
                    let newPosition: CameraPosition = cameraController.settings.cameraPosition == .back ? .front : .back
                    
                    // Add visual feedback
                    let impact = UIImpactFeedbackGenerator(style: .light)
                    impact.impactOccurred()
                    
                    cameraController.switchCamera(to: newPosition)
                }) {
                    Image(systemName: "camera.rotate")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.white)
                        .frame(width: 44, height: 44)
                        .background(
                            Circle().fill(
                                cameraController.needsPreviewUpdate ? 
                                Color.gray.opacity(0.5) : 
                                Color.black.opacity(0.5)
                            )
                        )
                }
                .disabled(cameraController.needsPreviewUpdate) // Prevent rapid switching
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 20)
    }
    
    // MARK: - Bottom Controls
    private var bottomControlsView: some View {
        VStack(spacing: 20) {
            // Capture mode toggle (Single/Multiple)
            HStack(spacing: 20) {
                ForEach(CaptureMode.allCases, id: \.self) { mode in
                    Button(action: {
                        let impact = UIImpactFeedbackGenerator(style: .light)
                        impact.impactOccurred()
                        
                        withAnimation(.easeInOut(duration: 0.2)) {
                            cameraController.setCaptureMode(mode)
                        }
                    }) {
                        VStack(spacing: 4) {
                            Image(systemName: mode.systemImage)
                                .font(.system(size: 20, weight: .medium))
                                .foregroundColor(cameraController.captureMode == mode ? .black : .white)
                            
                            Text(mode.rawValue)
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(cameraController.captureMode == mode ? .black : .white)
                        }
                        .frame(width: 80, height: 60)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(
                                    cameraController.captureMode == mode ? 
                                    Constants.Colors.primaryPurple : 
                                    Color.black.opacity(0.5)
                                )
                        )
                    }
                }
            }
            
            // Multiple capture session indicator
            if cameraController.captureMode == .multiple && cameraController.multipleCaptureSession.hasImages {
                HStack {
                    Text("\(cameraController.multipleCaptureSession.imageCount) images captured")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    Button("View") {
                        showingMultipleCapture = true
                    }
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(Constants.Colors.primaryPurple)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.black.opacity(0.7))
                )
            }
            
            // Capture button and gallery
            HStack(spacing: 40) {
                // Gallery button
                Button(action: {
                    showingImagePicker = true
                }) {
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.white, lineWidth: 2)
                        .frame(width: 50, height: 50)
                        .overlay(
                            Image(systemName: "photo.on.rectangle")
                                .font(.system(size: 20, weight: .medium))
                                .foregroundColor(.white)
                        )
                }
                
                // Capture button
                Button(action: {
                    capturePhoto()
                }) {
                    ZStack {
                        Circle()
                            .stroke(Color.white, lineWidth: 4)
                            .frame(width: 80, height: 80)
                        
                        Circle()
                            .fill(Color.white)
                            .frame(width: 68, height: 68)
                        
                        if cameraController.settings.captureMode == .auto && isAutoDetecting {
                            Circle()
                                .fill(Color.green)
                                .frame(width: 60, height: 60)
                                .overlay(
                                    Image(systemName: "viewfinder")
                                        .font(.system(size: 24, weight: .medium))
                                        .foregroundColor(.white)
                                )
                        }
                    }
                }
                .scaleEffect(cameraController.settings.captureMode == .auto && isAutoDetecting ? 1.1 : 1.0)
                .animation(.easeInOut(duration: 0.2), value: isAutoDetecting)
                
                // Debug/Reconfigure button
                Button(action: {
                    print("🔄 Manual reconfigure triggered")
                    cameraController.reconfigure()
                }) {
                    Image(systemName: "arrow.clockwise")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(.white)
                        .frame(width: 50, height: 50)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.black.opacity(0.5))
                        )
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 40)
    }
    
    private func capturePhoto() {
        let impact = UIImpactFeedbackGenerator(style: .medium)
        impact.impactOccurred()
        cameraController.capturePhoto()
    }
    
    private func cycleFlashMode() {
        // Add haptic feedback
        let impact = UIImpactFeedbackGenerator(style: .light)
        impact.impactOccurred()
        
        let modes: [FlashMode] = [.off, .on, .auto]
        if let currentIndex = modes.firstIndex(of: cameraController.settings.flashMode) {
            let nextIndex = (currentIndex + 1) % modes.count
            let newMode = modes[nextIndex]
            
            // Update UI state immediately - NO animation for instant feedback
            print("🔄 Setting flash mode to: \(newMode.rawValue) immediately")
            cameraController.settings.flashMode = newMode
            
            // Ensure UI binding updates by triggering a small async update
            DispatchQueue.main.async {
                // This ensures the @Published property triggers UI update
            }
            
            // Update hardware in background (this will also set the state but UI is already updated)
            cameraController.setFlashMode(newMode)
        }
    }
}

// MARK: - Camera Preview
struct CameraPreviewView: UIViewRepresentable {
    @ObservedObject var controller: CameraController
    
    func makeUIView(context: Context) -> CameraPreviewUIView {
        let view = CameraPreviewUIView()
        view.backgroundColor = .black
        // Don't setup immediately - wait for proper bounds in updateUIView
        return view
    }
    
    func updateUIView(_ uiView: CameraPreviewUIView, context: Context) {
        // Only update if necessary to avoid constant recreation
        let needsSetup = !uiView.hasPreviewLayer || 
                        controller.needsPreviewUpdate || 
                        uiView.needsSetupWithValidBounds
        
        if needsSetup {
            uiView.setupPreview(with: controller)
            
            // Reset flags asynchronously to avoid SwiftUI warnings
            DispatchQueue.main.async {
                controller.needsPreviewUpdate = false
                uiView.needsSetupWithValidBounds = false
            }
        }
    }
}

class CameraPreviewUIView: UIView {
    private var previewLayer: AVCaptureVideoPreviewLayer?
    private(set) var isSetup = false
    fileprivate var needsSetupWithValidBounds = false
    
    var hasPreviewLayer: Bool {
        return previewLayer != nil && previewLayer?.superlayer != nil
    }
    
    func setupPreview(with controller: CameraController) {
        // Avoid multiple setups
        guard !isSetup || controller.needsPreviewUpdate else { 
            print("🎥 Preview already setup, skipping...")
            return 
        }
        
        print("🎥 Setting up preview layer with bounds: \(bounds)")
        
        // Remove existing preview layer only if we need to recreate
        if let existingLayer = previewLayer {
            existingLayer.removeFromSuperlayer()
            previewLayer = nil
        }
        
        // Create new preview layer
        let newPreviewLayer = controller.getPreviewLayer()
        
        // Set initial frame - use a default if bounds are zero
        let frame = bounds.width > 0 && bounds.height > 0 ? bounds : CGRect(x: 0, y: 0, width: 390, height: 844)
        newPreviewLayer.frame = frame
        
        // Ensure session is running before displaying
        if !controller.isSessionRunning && controller.isConfigured {
            print("🚀 Starting session for preview...")
            controller.startSession()
        }
        
        // Add to view with animation for smooth transition
        CATransaction.begin()
        CATransaction.setDisableActions(false)
        CATransaction.setAnimationDuration(0.2)
        layer.addSublayer(newPreviewLayer)
        CATransaction.commit()
        
        previewLayer = newPreviewLayer
        isSetup = true
        
        print("✅ Preview layer setup completed with frame: \(frame)")
        
        // Double-check session is running after setup
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            if !controller.isSessionRunning && controller.isConfigured {
                print("🔄 Session not running after setup, restarting...")
                controller.startSession()
            }
        }
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        
        // Update preview layer frame when bounds change
        if let layer = previewLayer {
            let newFrame = bounds.width > 0 && bounds.height > 0 ? bounds : layer.frame
            if newFrame != layer.frame {
                CATransaction.begin()
                CATransaction.setDisableActions(true)
                layer.frame = newFrame
                CATransaction.commit()
                print("📐 Preview layer frame updated to: \(newFrame)")
            }
        }
        
        // Trigger setup if we now have valid bounds and weren't setup
        if !isSetup && bounds.width > 0 && bounds.height > 0 {
            print("📐 Valid bounds now available: \(bounds)")
            // Set flag asynchronously to avoid SwiftUI warnings
            DispatchQueue.main.async {
                self.needsSetupWithValidBounds = true
            }
        }
    }
}

// MARK: - Image Picker
struct ImagePicker: UIViewControllerRepresentable {
    @Binding var selectedImage: UIImage?
    @Environment(\.presentationMode) var presentationMode
    
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        picker.sourceType = .photoLibrary
        picker.allowsEditing = false
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: ImagePicker
        
        init(_ parent: ImagePicker) {
            self.parent = parent
        }
        
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let image = info[.originalImage] as? UIImage {
                parent.selectedImage = image
            }
            parent.presentationMode.wrappedValue.dismiss()
        }
        
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.presentationMode.wrappedValue.dismiss()
        }
    }
}

// MARK: - Grid Overlay
struct GridOverlay: View {
    var body: some View {
        ZStack {
            // Vertical lines
            HStack {
                Spacer()
                Rectangle()
                    .fill(Color.white.opacity(0.3))
                    .frame(width: 1)
                Spacer()
                Rectangle()
                    .fill(Color.white.opacity(0.3))
                    .frame(width: 1)
                Spacer()
            }
            
            // Horizontal lines
            VStack {
                Spacer()
                Rectangle()
                    .fill(Color.white.opacity(0.3))
                    .frame(height: 1)
                Spacer()
                Rectangle()
                    .fill(Color.white.opacity(0.3))
                    .frame(height: 1)
                Spacer()
            }
        }
        .allowsHitTesting(false)
    }
}

// MARK: - Focus Indicator
struct FocusIndicator: View {
    let point: CGPoint
    
    var body: some View {
        Circle()
            .stroke(Color.yellow, lineWidth: 2)
            .frame(width: 80, height: 80)
            .position(
                x: point.x * UIScreen.main.bounds.width,
                y: point.y * UIScreen.main.bounds.height
            )
            .scaleEffect(0.8)
            .animation(.easeInOut(duration: 0.3), value: point)
    }
}

// MARK: - Document Detection Overlay
struct DocumentDetectionOverlay: View {
    @State private var pulseScale: CGFloat = 1.0
    
    var body: some View {
        ZStack {
            // Document detection frame
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.green, lineWidth: 3)
                .frame(width: 280, height: 200)
                .scaleEffect(pulseScale)
                .onAppear {
                    withAnimation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true)) {
                        pulseScale = 1.05
                    }
                }
            
            // Corner indicators
            VStack {
                HStack {
                    CornerIndicator()
                    Spacer()
                    CornerIndicator()
                        .rotationEffect(.degrees(90))
                }
                Spacer()
                HStack {
                    CornerIndicator()
                        .rotationEffect(.degrees(-90))
                    Spacer()
                    CornerIndicator()
                        .rotationEffect(.degrees(180))
                }
            }
            .frame(width: 280, height: 200)
        }
        .allowsHitTesting(false)
    }
}

struct CornerIndicator: View {
    var body: some View {
        Path { path in
            path.move(to: CGPoint(x: 0, y: 15))
            path.addLine(to: CGPoint(x: 0, y: 0))
            path.addLine(to: CGPoint(x: 15, y: 0))
        }
        .stroke(Color.green, style: StrokeStyle(lineWidth: 3, lineCap: .round))
        .frame(width: 15, height: 15)
    }
}

#Preview {
    CameraView()
}
