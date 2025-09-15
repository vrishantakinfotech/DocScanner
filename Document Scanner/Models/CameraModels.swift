//
//  CameraModels.swift
//  Document Scanner
//
//  Created by Jigar on 30/08/25.
//

import Foundation
import UIKit
import AVFoundation

// MARK: - Camera Capture Mode
enum CameraCaptureMode: String, CaseIterable {
    case auto = "Auto"
    case manual = "Manual"
    
    var systemImage: String {
        switch self {
        case .auto:
            return "camera.aperture"
        case .manual:
            return "camera.fill"
        }
    }
}

// MARK: - Camera Position
enum CameraPosition: String, CaseIterable {
    case back = "Back"
    case front = "Front"
    
    var avPosition: AVCaptureDevice.Position {
        switch self {
        case .back:
            return .back
        case .front:
            return .front
        }
    }
    
    var systemImage: String {
        switch self {
        case .back:
            return "camera"
        case .front:
            return "camera.rotate"
        }
    }
}

// MARK: - Flash Mode
enum FlashMode: String, CaseIterable {
    case off = "Off"
    case on = "On"
    case auto = "Auto"
    
    var avFlashMode: AVCaptureDevice.FlashMode {
        switch self {
        case .off:
            return .off
        case .on:
            return .on
        case .auto:
            return .auto
        }
    }
    
    var systemImage: String {
        switch self {
        case .off:
            return "bolt.slash"
        case .on:
            return "bolt.fill"
        case .auto:
            return "bolt.badge.a"
        }
    }
}

// MARK: - Torch Mode
enum TorchMode: String, CaseIterable {
    case off = "Off"
    case on = "On"
    
    var avTorchMode: AVCaptureDevice.TorchMode {
        switch self {
        case .off:
            return .off
        case .on:
            return .on
        }
    }
    
    var systemImage: String {
        switch self {
        case .off:
            return "flashlight.off.fill"
        case .on:
            return "flashlight.on.fill"
        }
    }
}

// MARK: - Document Filter Type
enum DocumentFilter: String, CaseIterable, Codable {
    case none = "None"
    case blackWhite = "B&W"
    case grayscale = "Grayscale"
    case color = "Color"
    case vintage = "Vintage"
    case vivid = "Vivid"
    
    var displayName: String {
        return self.rawValue
    }
    
    var systemImage: String {
        switch self {
        case .none:
            return "camera.filters"
        case .blackWhite:
            return "circle.lefthalf.filled"
        case .grayscale:
            return "circle.grid.cross"
        case .color:
            return "paintpalette"
        case .vintage:
            return "photo.artframe"
        case .vivid:
            return "sun.max"
        }
    }
}

// MARK: - Post Capture Action
enum PostCaptureAction: String, CaseIterable {
    case auto = "Auto"
    case retake = "Retake"
    case crop = "Crop"
    case filter = "Filter"
    case resize = "Resize"
    case watermark = "Watermark"
    case save = "Save"
    
    var systemImage: String {
        switch self {
        case .auto:
            return "wand.and.stars"
        case .retake:
            return "camera.rotate"
        case .crop:
            return "crop"
        case .filter:
            return "camera.filters"
        case .resize:
            return "arrow.up.left.and.arrow.down.right"
        case .watermark:
            return "photo.badge.plus"
        case .save:
            return "checkmark.circle.fill"
        }
    }
    
    var backgroundColor: String {
        switch self {
        case .auto:
            return "primaryPurple"
        case .retake:
            return "accentOrange"
        case .crop:
            return "accentBlue"
        case .filter:
            return "accentPink"
        case .resize:
            return "secondaryPurple"
        case .watermark:
            return "accentBlue"
        case .save:
            return "primaryPurple"
        }
    }
}

// MARK: - Captured Document
struct CapturedDocument {
    let id = UUID()
    let originalImage: UIImage
    var processedImage: UIImage
    var cropRect: CGRect?
    var appliedFilter: DocumentFilter = .none
    var currentFilter: DocumentFilter = .none
    var isAutoProcessed: Bool = false
    var watermarkConfiguration: WatermarkConfiguration?
    var hasWatermark: Bool = false
    let captureDate = Date()
    
    init(image: UIImage) {
        self.originalImage = image
        self.processedImage = image
    }
}

// MARK: - Camera Settings
class CameraSettings: ObservableObject {
    @Published var captureMode: CameraCaptureMode = .manual
    @Published var cameraPosition: CameraPosition = .back
    @Published var flashMode: FlashMode = .off
    @Published var torchMode: TorchMode = .off
    @Published var isGridVisible: Bool = true
    @Published var currentFilter: DocumentFilter = .none
    
    var canUseFlash: Bool {
        return cameraPosition == .back
    }
    
    var canUseTorch: Bool {
        return cameraPosition == .back
    }
}
