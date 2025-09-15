//
//  MultipleCaptureModels.swift
//  Document Scanner
//
//  Created by Jigar on 30/08/25.
//

import Foundation
import UIKit
import PDFKit

// MARK: - Multiple Capture Session
class MultipleCaptureSession: ObservableObject {
    @Published var capturedImages: [CapturedImageItem] = []
    @Published var isActive = false
    @Published var currentMode: CaptureMode = .single
    
    var hasImages: Bool {
        return !capturedImages.isEmpty
    }
    
    var imageCount: Int {
        return capturedImages.count
    }
    
    func addImage(_ image: UIImage) {
        let imageItem = CapturedImageItem(
            id: UUID(),
            originalImage: image,
            processedImage: image,
            captureDate: Date()
        )
        capturedImages.append(imageItem)
    }
    
    func removeImage(at index: Int) {
        guard index < capturedImages.count else { return }
        capturedImages.remove(at: index)
    }
    
    func updateImage(at index: Int, with newImage: UIImage) {
        guard index < capturedImages.count else { return }
        capturedImages[index].processedImage = newImage
    }
    
    func clearAll() {
        capturedImages.removeAll()
    }
    
    func startSession() {
        isActive = true
        clearAll()
    }
    
    func endSession() {
        isActive = false
    }
}

// MARK: - Captured Image Item
struct CapturedImageItem: Identifiable, Codable {
    let id: UUID
    let originalImage: UIImage
    var processedImage: UIImage
    let captureDate: Date
    var cropRect: CGRect?
    var appliedFilter: DocumentFilter = .none
    var isAutoProcessed: Bool = false
    var watermarkConfiguration: WatermarkConfiguration?
    var hasWatermark: Bool = false
    
    init(id: UUID = UUID(), originalImage: UIImage, processedImage: UIImage, captureDate: Date = Date()) {
        self.id = id
        self.originalImage = originalImage
        self.processedImage = processedImage
        self.captureDate = captureDate
    }
    
    // MARK: - Codable Implementation
    enum CodingKeys: String, CodingKey {
        case id, captureDate, cropRect, appliedFilter, isAutoProcessed, watermarkConfiguration, hasWatermark
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        captureDate = try container.decode(Date.self, forKey: .captureDate)
        cropRect = try container.decodeIfPresent(CGRect.self, forKey: .cropRect)
        appliedFilter = try container.decode(DocumentFilter.self, forKey: .appliedFilter)
        isAutoProcessed = try container.decode(Bool.self, forKey: .isAutoProcessed)
        watermarkConfiguration = try container.decodeIfPresent(WatermarkConfiguration.self, forKey: .watermarkConfiguration)
        hasWatermark = try container.decode(Bool.self, forKey: .hasWatermark)
        
        // For images, we'll need to handle them separately since UIImage doesn't conform to Codable
        originalImage = UIImage()
        processedImage = UIImage()
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(captureDate, forKey: .captureDate)
        try container.encodeIfPresent(cropRect, forKey: .cropRect)
        try container.encode(appliedFilter, forKey: .appliedFilter)
        try container.encode(isAutoProcessed, forKey: .isAutoProcessed)
        try container.encodeIfPresent(watermarkConfiguration, forKey: .watermarkConfiguration)
        try container.encode(hasWatermark, forKey: .hasWatermark)
    }
}

// MARK: - Capture Mode
enum CaptureMode: String, CaseIterable {
    case single = "Single"
    case multiple = "Multiple"
    
    var systemImage: String {
        switch self {
        case .single:
            return "camera"
        case .multiple:
            return "camera.badge.ellipsis"
        }
    }
    
    var description: String {
        switch self {
        case .single:
            return "Capture one image at a time"
        case .multiple:
            return "Capture multiple images for PDF"
        }
    }
}

// MARK: - PDF Generation Options
struct PDFGenerationOptions {
    var pageSize: PDFPageSize = .a4
    var orientation: PDFOrientation = .portrait
    var margin: CGFloat = 20
    var quality: PDFQuality = .high
    var includeMetadata: Bool = true
    var fileName: String = ""
    
    init() {
        fileName = "Document_\(DateFormatter().string(from: Date()))"
    }
}

// MARK: - PDF Page Size
enum PDFPageSize: String, CaseIterable {
    case a4 = "A4"
    case letter = "Letter"
    case legal = "Legal"
    case a3 = "A3"
    
    var systemImage: String {
        switch self {
        case .a4:
            return "doc.text"
        case .letter:
            return "doc.text.fill"
        case .legal:
            return "doc.richtext"
        case .a3:
            return "doc.richtext.fill"
        }
    }
    
    var size: CGSize {
        switch self {
        case .a4:
            return CGSize(width: 595, height: 842) // A4 in points
        case .letter:
            return CGSize(width: 612, height: 792) // Letter in points
        case .legal:
            return CGSize(width: 612, height: 1008) // Legal in points
        case .a3:
            return CGSize(width: 842, height: 1191) // A3 in points
        }
    }
}

// MARK: - PDF Orientation
enum PDFOrientation: String, CaseIterable {
    case portrait = "Portrait"
    case landscape = "Landscape"
    
    var systemImage: String {
        switch self {
        case .portrait:
            return "rectangle.portrait"
        case .landscape:
            return "rectangle"
        }
    }
}

// MARK: - PDF Quality
enum PDFQuality: String, CaseIterable {
    case low = "Low"
    case medium = "Medium"
    case high = "High"
    
    var systemImage: String {
        switch self {
        case .low:
            return "photo"
        case .medium:
            return "photo.fill"
        case .high:
            return "photo.artframe"
        }
    }
    
    var compressionQuality: CGFloat {
        switch self {
        case .low:
            return 0.3
        case .medium:
            return 0.7
        case .high:
            return 0.9
        }
    }
}

// MARK: - PDF Generator
class PDFGenerator: ObservableObject {
    @Published var isGenerating = false
    @Published var generationProgress: Double = 0.0
    
    func generatePDF(from images: [CapturedImageItem], options: PDFGenerationOptions) async -> URL? {
        await MainActor.run {
            isGenerating = true
            generationProgress = 0.0
        }
        
        let pdfDocument = PDFDocument()
        let pageSize = options.pageSize.size
        let margin = options.margin
        
        for (index, imageItem) in images.enumerated() {
            await MainActor.run {
                generationProgress = Double(index) / Double(images.count)
            }
            
            // Create PDF page
            let page = PDFPage()
            
            // Calculate image size to fit page with margins
            let availableWidth = pageSize.width - (margin * 2)
            let availableHeight = pageSize.height - (margin * 2)
            
            let imageSize = imageItem.processedImage.size
            let aspectRatio = imageSize.width / imageSize.height
            
            var targetSize: CGSize
            if aspectRatio > (availableWidth / availableHeight) {
                // Image is wider than available space
                targetSize = CGSize(width: availableWidth, height: availableWidth / aspectRatio)
            } else {
                // Image is taller than available space
                targetSize = CGSize(width: availableHeight * aspectRatio, height: availableHeight)
            }
            
            // Center the image on the page
            let x = (pageSize.width - targetSize.width) / 2
            let y = (pageSize.height - targetSize.height) / 2
            
            let imageRect = CGRect(x: x, y: y, width: targetSize.width, height: targetSize.height)
            
            // Create PDF page with image
            if let pdfPage = createPDFPage(from: imageItem.processedImage, rect: imageRect, pageSize: pageSize) {
                pdfDocument.insert(pdfPage, at: index)
            }
        }
        
        await MainActor.run {
            generationProgress = 1.0
        }
        
        // Save PDF to app documents directory
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let fileName = "\(options.fileName)_\(UUID().uuidString).pdf"
        let fileURL = documentsPath.appendingPathComponent(fileName)
        
        if pdfDocument.write(to: fileURL) {
            await MainActor.run {
                isGenerating = false
            }
            return fileURL
        } else {
            await MainActor.run {
                isGenerating = false
            }
            return nil
        }
    }
    
    private func createPDFPage(from image: UIImage, rect: CGRect, pageSize: CGSize) -> PDFPage? {
        let pdfData = NSMutableData()
        
        UIGraphicsBeginPDFContextToData(pdfData, CGRect(origin: .zero, size: pageSize), nil)
        UIGraphicsBeginPDFPage()
        
        image.draw(in: rect)
        
        UIGraphicsEndPDFContext()
        
        if let pdfDocument = PDFDocument(data: pdfData as Data),
           let page = pdfDocument.page(at: 0) {
            return page
        }
        
        return nil
    }
}
