//
//  CameraController.swift
//  Document Scanner
//
//  Created by Jigar on 30/08/25.
//

import AVFoundation
import UIKit
import SwiftUI

class CameraController: NSObject, ObservableObject {
    @Published var isSessionRunning = false
    @Published var isConfigured = false
    @Published var capturedImage: UIImage?
    @Published var isFocusing = false
    @Published var focusPoint: CGPoint = .zero
    @Published var permissionGranted = false
    @Published var needsPreviewUpdate = false
    @Published var captureMode: CaptureMode = .single
    @Published var multipleCaptureSession = MultipleCaptureSession()
    
    private let session = AVCaptureSession()
    private var videoInput: AVCaptureDeviceInput?
    private var photoOutput: AVCapturePhotoOutput?
    private var currentDevice: AVCaptureDevice?
    private var previewLayer: AVCaptureVideoPreviewLayer?
    
    private let sessionQueue = DispatchQueue(label: "camera.session.queue")
    @Published var settings = CameraSettings()
    
    override init() {
        super.init()
        checkPermissions()
    }
    
    func checkPermissions() {
        let status = AVCaptureDevice.authorizationStatus(for: .video)
        print("📷 Camera authorization status: \(status.rawValue)")
        
        switch status {
        case .authorized:
            print("✅ Camera permission authorized")
            DispatchQueue.main.async {
                self.permissionGranted = true
            }
            // Configure session immediately if permission is granted
            if !isConfigured {
                self.configure()
            }
        case .notDetermined:
            print("❓ Camera permission not determined, requesting...")
            requestPermission()
        case .denied:
            print("❌ Camera permission denied")
            DispatchQueue.main.async {
                self.permissionGranted = false
            }
        case .restricted:
            print("🚫 Camera permission restricted")
            DispatchQueue.main.async {
                self.permissionGranted = false
            }
        @unknown default:
            print("❓ Unknown camera permission status")
            DispatchQueue.main.async {
                self.permissionGranted = false
            }
        }
    }
    
    func requestPermission() {
        AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
            print("📱 Permission request result: \(granted)")
            DispatchQueue.main.async {
                self?.permissionGranted = granted
                if granted {
                    print("✅ Permission granted, configuring camera...")
                    self?.configure()
                } else {
                    print("❌ Permission denied by user")
                }
            }
        }
    }
    
    func configure() {
        print("🔧 Configure called")
        sessionQueue.async { [weak self] in
            self?.configureSession()
        }
    }
    
    // Add method to force reconfigure if needed
    func reconfigure() {
        print("🔄 Reconfiguring camera session...")
        sessionQueue.async { [weak self] in
            guard let self = self else { return }
            
            // Stop session if running
            if self.session.isRunning {
                self.session.stopRunning()
                DispatchQueue.main.async {
                    self.isSessionRunning = false
                }
            }
            
            // Reset preview layer
            self.resetPreviewLayer()
            
            // Reset configuration flag
            DispatchQueue.main.async {
                self.isConfigured = false
            }
            
            // Wait a moment then reconfigure
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                self.configureSession()
                
                // Wait for configuration then restart
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    if self.isConfigured {
                        self.startSession()
                    }
                }
            }
        }
    }
    
    func restartSession() {
        print("🔄 Restarting camera session...")
        sessionQueue.async { [weak self] in
            guard let self = self else { return }
            
            if self.session.isRunning {
                self.session.stopRunning()
                DispatchQueue.main.async {
                    self.isSessionRunning = false
                }
            }
            
            // Wait a moment then restart
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                self.startSession()
                self.needsPreviewUpdate = true
            }
        }
    }
    
    func resumePreviewAfterCapture() {
        print("🎥 Resuming preview after photo capture...")
        
        // Ensure session is running
        if !isSessionRunning {
            startSession()
        }
        
        // Refresh preview layer
        DispatchQueue.main.async {
            self.needsPreviewUpdate = true
        }
        
        // Double check after a short delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            if !self.isSessionRunning {
                print("🔄 Session stopped after capture, restarting...")
                self.startSession()
            }
        }
    }
    
    private func configureSession() {
        guard !isConfigured else { 
            print("Session already configured")
            return 
        }
        
        print("Starting camera session configuration...")
        session.beginConfiguration()
        
        // Configure session preset
        if session.canSetSessionPreset(.photo) {
            session.sessionPreset = .photo
            print("Session preset set to .photo")
        } else {
            print("Cannot set photo preset, using default")
        }
        
        // Add video input
        do {
            guard let camera = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back) else {
                print("❌ No back camera available")
                session.commitConfiguration()
                return
            }
            
            print("✅ Found back camera: \(camera.localizedName)")
            
            let videoInput = try AVCaptureDeviceInput(device: camera)
            
            // Remove existing inputs first
            session.inputs.forEach { session.removeInput($0) }
            
            if session.canAddInput(videoInput) {
                session.addInput(videoInput)
                self.videoInput = videoInput
                self.currentDevice = camera
                print("✅ Video input added successfully")
            } else {
                print("❌ Cannot add video input")
                session.commitConfiguration()
                return
            }
        } catch {
            print("❌ Could not create video input: \(error.localizedDescription)")
            session.commitConfiguration()
            return
        }
        
        // Add photo output
        let photoOutput = AVCapturePhotoOutput()
        
        // Remove existing outputs first
        session.outputs.forEach { session.removeOutput($0) }
        
        if session.canAddOutput(photoOutput) {
            session.addOutput(photoOutput)
            self.photoOutput = photoOutput
            print("✅ Photo output added successfully")
            
            // Configure photo output
            if #available(iOS 10.0, *) {
                photoOutput.isHighResolutionCaptureEnabled = true
                print("✅ High resolution capture enabled")
            }
            
            if #available(iOS 10.0, *) {
                if photoOutput.isLivePhotoCaptureSupported {
                    photoOutput.isLivePhotoCaptureEnabled = false
                    print("✅ Live photo disabled")
                }
            }
        } else {
            print("❌ Cannot add photo output")
        }
        
        session.commitConfiguration()
        print("✅ Camera session configuration completed")
        
        DispatchQueue.main.async {
            self.isConfigured = true
            print("✅ Camera marked as configured")
        }
    }
    
    func startSession() {
        sessionQueue.async { [weak self] in
            guard let self = self else { 
                print("❌ Self is nil in startSession")
                return 
            }
            
            guard self.isConfigured else { 
                print("❌ Session not configured yet, cannot start")
                return 
            }
            
            if !self.session.isRunning {
                print("🚀 Starting camera session...")
                self.session.startRunning()
                
                DispatchQueue.main.async {
                    self.isSessionRunning = true
                    print("✅ Camera session started successfully")
                }
            } else {
                print("ℹ️ Camera session already running")
            }
        }
    }
    
    func stopSession() {
        sessionQueue.async { [weak self] in
            guard let self = self else { return }
            
            if self.session.isRunning {
                print("⏹️ Stopping camera session...")
                self.session.stopRunning()
                DispatchQueue.main.async {
                    self.isSessionRunning = false
                    print("✅ Camera session stopped")
                }
            }
        }
    }
    
    func capturePhoto() {
        guard let photoOutput = photoOutput else { 
            print("❌ Photo output not available")
            return 
        }
        
        print("📸 Capturing photo...")
        
        sessionQueue.async {
            var settings = AVCapturePhotoSettings()
            
            // Configure photo settings for iOS compatibility
            if #available(iOS 11.0, *) {
                if photoOutput.availablePhotoCodecTypes.contains(.hevc) {
                    settings = AVCapturePhotoSettings(format: [AVVideoCodecKey: AVVideoCodecType.hevc])
                }
            }
            
            // Set flash mode
            if let device = self.currentDevice, device.hasFlash {
                settings.flashMode = self.settings.flashMode.avFlashMode
            }
            
            // Enable high resolution capture
            if #available(iOS 10.0, *) {
                settings.isHighResolutionPhotoEnabled = true
            }
            
            photoOutput.capturePhoto(with: settings, delegate: self)
        }
    }
    
    func setCaptureMode(_ mode: CaptureMode) {
        captureMode = mode
        
        if mode == .multiple {
            multipleCaptureSession.startSession()
        } else {
            multipleCaptureSession.endSession()
        }
    }
    
    func addToMultipleCapture(_ image: UIImage) {
        if captureMode == .multiple {
            multipleCaptureSession.addImage(image)
        }
    }
    
    func clearMultipleCapture() {
        multipleCaptureSession.clearAll()
    }
    
    func switchCamera(to position: CameraPosition) {
        print("🔄 Switching camera to: \(position.rawValue)")
        
        sessionQueue.async { [weak self] in
            guard let self = self else { return }
            
            // Add visual feedback for switching
            DispatchQueue.main.async {
                self.needsPreviewUpdate = true
            }
            
            self.session.beginConfiguration()
            
            // Remove current input
            if let videoInput = self.videoInput {
                self.session.removeInput(videoInput)
            }
            
            // Add new input
            do {
                let camera = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: position.avPosition)
                guard let camera = camera else { 
                    print("❌ Camera not available for position: \(position)")
                    self.session.commitConfiguration()
                    return 
                }
                
                let videoInput = try AVCaptureDeviceInput(device: camera)
                if self.session.canAddInput(videoInput) {
                    self.session.addInput(videoInput)
                    self.videoInput = videoInput
                    self.currentDevice = camera
                    
                    print("✅ Camera switched to: \(position.rawValue)")
                } else {
                    print("❌ Cannot add video input for position: \(position)")
                }
            } catch {
                print("❌ Could not switch camera: \(error)")
            }
            
            self.session.commitConfiguration()
            
            // Update UI on main thread
            DispatchQueue.main.async {
                self.settings.cameraPosition = position
                // Small delay to let the session settle
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    self.needsPreviewUpdate = true
                }
            }
        }
    }
    
    func setTorchMode(_ mode: TorchMode) {
        guard let device = currentDevice, device.hasTorch else { 
            print("Torch not available on current device")
            return 
        }
        
        sessionQueue.async {
            do {
                try device.lockForConfiguration()
                device.torchMode = mode.avTorchMode
                device.unlockForConfiguration()
                
                DispatchQueue.main.async {
                    if self.settings.torchMode != mode {
                        self.settings.torchMode = mode
                    }
                    print("Torch mode set to: \(mode.rawValue)")
                }
            } catch {
                print("Could not set torch mode: \(error)")
            }
        }
    }
    
    func setFlashMode(_ mode: FlashMode) {
        // Only update if different to avoid duplicate state changes
        DispatchQueue.main.async {
            if self.settings.flashMode != mode {
                self.settings.flashMode = mode
            }
            print("Flash mode set to: \(mode.rawValue)")
        }
    }
    
    func focusAt(point: CGPoint) {
        guard let device = currentDevice else { return }
        
        sessionQueue.async {
            do {
                try device.lockForConfiguration()
                
                if device.isFocusPointOfInterestSupported {
                    device.focusPointOfInterest = point
                    device.focusMode = .autoFocus
                }
                
                if device.isExposurePointOfInterestSupported {
                    device.exposurePointOfInterest = point
                    device.exposureMode = .autoExpose
                }
                
                device.unlockForConfiguration()
                
                DispatchQueue.main.async {
                    self.focusPoint = point
                    self.isFocusing = true
                    
                    // Hide focus indicator after delay
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                        self.isFocusing = false
                    }
                }
            } catch {
                print("Could not focus camera: \(error)")
            }
        }
    }
    
    func getPreviewLayer() -> AVCaptureVideoPreviewLayer {
        // Return existing layer if available, otherwise create new one
        if let existingLayer = previewLayer {
            print("🎥 Returning existing preview layer")
            return existingLayer
        } else {
            print("🎥 Creating new preview layer...")
            let layer = AVCaptureVideoPreviewLayer(session: session)
            layer.videoGravity = .resizeAspectFill
            self.previewLayer = layer
            
            // Ensure the layer is properly connected
            if session.isRunning {
                print("✅ Preview layer created with running session")
            } else {
                print("⚠️ Preview layer created but session not running yet")
            }
            
            return layer
        }
    }
    
    func resetPreviewLayer() {
        print("🔄 Resetting preview layer...")
        previewLayer?.removeFromSuperlayer()
        previewLayer = nil
        // Set flag asynchronously to avoid SwiftUI warnings
        DispatchQueue.main.async {
            self.needsPreviewUpdate = true
        }
    }
}

// MARK: - AVCapturePhotoCaptureDelegate
extension CameraController: AVCapturePhotoCaptureDelegate {
    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        if let error = error {
            print("❌ Photo capture error: \(error)")
            return
        }
        
        guard let imageData = photo.fileDataRepresentation(),
              let image = UIImage(data: imageData) else {
            print("❌ Could not create image from photo data")
            return
        }
        
        print("✅ Photo captured successfully")
        
        DispatchQueue.main.async {
            if self.captureMode == .multiple {
                // Add to multiple capture session
                self.addToMultipleCapture(image)
                print("📸 Added image to multiple capture session. Total: \(self.multipleCaptureSession.imageCount)")
            } else {
                // Single capture mode
                self.capturedImage = image
            }
            
            // Ensure preview continues running after capture
            self.resumePreviewAfterCapture()
        }
    }
    
    func photoOutput(_ output: AVCapturePhotoOutput, willCapturePhotoFor resolvedSettings: AVCaptureResolvedPhotoSettings) {
        // This is called just before the photo is captured
        print("📸 About to capture photo...")
        
        // Ensure session stays running during capture
        DispatchQueue.main.async {
            if !self.isSessionRunning {
                print("🔄 Starting session before capture...")
                self.startSession()
            }
        }
    }
    
    func photoOutput(_ output: AVCapturePhotoOutput, didCapturePhotoFor resolvedSettings: AVCaptureResolvedPhotoSettings) {
        // This is called immediately after the photo is captured
        print("📸 Photo capture completed")
        
        // Keep session running for continuous preview
        DispatchQueue.main.async {
            if !self.isSessionRunning {
                print("🔄 Restarting session after capture...")
                self.startSession()
            }
        }
    }
}
