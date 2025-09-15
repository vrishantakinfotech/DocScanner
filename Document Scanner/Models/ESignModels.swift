//
//  ESignModels.swift
//  Document Scanner
//
//  Created by Jigar on 30/08/25.
//

import Foundation
import UIKit
import PDFKit

// MARK: - Stroke Model
struct Stroke: Codable {
    var points: [CGPoint] = []
    
    enum CodingKeys: String, CodingKey {
        case points
    }
    
    init() {}
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let pointData = try container.decode([String].self, forKey: .points)
        points = pointData.compactMap { CGPointFromString($0) }
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        let pointStrings = points.map { CGPointToString($0) }
        try container.encode(pointStrings, forKey: .points)
    }
}

// MARK: - CGPoint Extensions
func CGPointToString(_ point: CGPoint) -> String {
    return "\(point.x),\(point.y)"
}

func CGPointFromString(_ string: String) -> CGPoint? {
    let components = string.split(separator: ",")
    guard components.count == 2,
          let x = Double(components[0]),
          let y = Double(components[1]) else {
        return nil
    }
    return CGPoint(x: x, y: y)
}

// MARK: - Signature Type
enum SignatureType: String, CaseIterable, Codable {
    case drawn = "Drawn"
    case typed = "Typed"
    case image = "Image"
    
    var systemImage: String {
        switch self {
        case .drawn:
            return "pencil.and.outline"
        case .typed:
            return "textformat"
        case .image:
            return "photo"
        }
    }
    
    var displayName: String {
        return self.rawValue
    }
}

// MARK: - Signature Position
enum SignaturePosition: String, CaseIterable, Codable {
    case bottomLeft = "Bottom Left"
    case bottomRight = "Bottom Right"
    case bottomCenter = "Bottom Center"
    case topLeft = "Top Left"
    case topRight = "Top Right"
    case topCenter = "Top Center"
    case center = "Center"
    case custom = "Custom"
    
    var systemImage: String {
        switch self {
        case .bottomLeft:
            return "arrow.down.left"
        case .bottomRight:
            return "arrow.down.right"
        case .bottomCenter:
            return "arrow.down"
        case .topLeft:
            return "arrow.up.left"
        case .topRight:
            return "arrow.up.right"
        case .topCenter:
            return "arrow.up"
        case .center:
            return "plus"
        case .custom:
            return "hand.draw"
        }
    }
    
    var displayName: String {
        return self.rawValue
    }
}

// MARK: - Signature Configuration
struct SignatureConfiguration: Codable {
    var id = UUID()
    var signatureType: SignatureType = .drawn
    var position: SignaturePosition = .bottomRight
    var customPosition: CGPoint = .zero
    var size: CGSize = CGSize(width: 200, height: 100)
    var opacity: Double = 1.0
    var rotation: Double = 0.0
    var color: String = "black"
    var backgroundColor: String = "transparent"
    var borderColor: String = "transparent"
    var borderWidth: Double = 0.0
    var fontName: String = "Helvetica"
    var fontSize: Double = 16.0
    var text: String = ""
    var imageData: Data?
    var drawnPathData: Data?
    var pageNumber: Int = 1
    var isVisible: Bool = true
    
    init() {
        // Default configuration
    }
    
    // MARK: - Codable Implementation
    enum CodingKeys: String, CodingKey {
        case id, signatureType, position, customPosition, size, opacity, rotation
        case color, backgroundColor, borderColor, borderWidth, fontName, fontSize
        case text, imageData, drawnPathData, pageNumber, isVisible
    }
}

// MARK: - Saved Signature
struct SavedSignature: Identifiable, Codable {
    let id = UUID()
    var name: String
    var signatureType: SignatureType
    var imageData: Data?
    var drawnPathData: Data?
    var text: String
    var fontName: String
    var fontSize: Double
    var color: String
    let createdDate: Date
    var modifiedDate: Date
    var isDefault: Bool = false
    
    init(name: String, signatureType: SignatureType) {
        self.name = name
        self.signatureType = signatureType
        self.text = ""
        self.fontName = "Helvetica"
        self.fontSize = 16.0
        self.color = "black"
        self.createdDate = Date()
        self.modifiedDate = Date()
    }
    
    // MARK: - Codable Implementation
    enum CodingKeys: String, CodingKey {
        case id, name, signatureType, imageData, drawnPathData, text
        case fontName, fontSize, color, createdDate, modifiedDate, isDefault
    }
}

// MARK: - ESign Session
class ESignSession: ObservableObject {
    @Published var pdfURL: URL?
    @Published var pdfDocument: PDFDocument?
    @Published var signatures: [SignatureConfiguration] = []
    @Published var selectedSignature: SignatureConfiguration?
    @Published var isProcessing = false
    @Published var isLoading = false
    @Published var currentPage: Int = 1
    @Published var totalPages: Int = 0
    
    var hasSignatures: Bool {
        return !signatures.isEmpty
    }
    
    func loadPDF(from url: URL) {
        isLoading = true
        pdfURL = url
        
        DispatchQueue.global(qos: .userInitiated).async {
            if let document = PDFDocument(url: url) {
                DispatchQueue.main.async {
                    self.pdfDocument = document
                    self.totalPages = document.pageCount
                    self.currentPage = 1
                    self.signatures.removeAll()
                    self.isLoading = false
                    print("✅ PDF loaded successfully: \(url.lastPathComponent)")
                }
            } else {
                DispatchQueue.main.async {
                    self.isLoading = false
                    print("❌ Failed to load PDF: \(url.lastPathComponent)")
                }
            }
        }
    }
    
    func addSignature(_ signature: SignatureConfiguration) {
        signatures.append(signature)
    }
    
    func removeSignature(at index: Int) {
        guard index < signatures.count else { return }
        signatures.remove(at: index)
    }
    
    func updateSignature(at index: Int, with signature: SignatureConfiguration) {
        guard index < signatures.count else { return }
        signatures[index] = signature
    }
    
    func clearAllSignatures() {
        signatures.removeAll()
    }
    
    func getSignaturesForPage(_ pageNumber: Int) -> [SignatureConfiguration] {
        return signatures.filter { $0.pageNumber == pageNumber }
    }
}

// MARK: - Signature Manager
class SignatureManager: ObservableObject {
    @Published var savedSignatures: [SavedSignature] = []
    
    private let userDefaults = UserDefaults.standard
    private let signaturesKey = "SavedSignatures"
    
    init() {
        loadSignatures()
    }
    
    func saveSignature(_ signature: SavedSignature) {
        if let index = savedSignatures.firstIndex(where: { $0.id == signature.id }) {
            savedSignatures[index] = signature
        } else {
            savedSignatures.append(signature)
        }
        persistSignatures()
    }
    
    func deleteSignature(_ signature: SavedSignature) {
        savedSignatures.removeAll { $0.id == signature.id }
        persistSignatures()
    }
    
    func getDefaultSignature() -> SavedSignature? {
        return savedSignatures.first { $0.isDefault }
    }
    
    func setDefaultSignature(_ signature: SavedSignature) {
        // Remove default from all signatures
        for index in savedSignatures.indices {
            savedSignatures[index].isDefault = false
        }
        
        // Set new default
        if let index = savedSignatures.firstIndex(where: { $0.id == signature.id }) {
            savedSignatures[index].isDefault = true
        }
        
        persistSignatures()
    }
    
    private func loadSignatures() {
        if let data = userDefaults.data(forKey: signaturesKey),
           let signatures = try? JSONDecoder().decode([SavedSignature].self, from: data) {
            savedSignatures = signatures
        }
    }
    
    private func persistSignatures() {
        if let data = try? JSONEncoder().encode(savedSignatures) {
            userDefaults.set(data, forKey: signaturesKey)
        }
    }
}

// MARK: - PDF ESign Generator
class PDFESignGenerator: ObservableObject {
    @Published var isProcessing = false
    @Published var processingProgress: Double = 0.0
    
    func addSignaturesToPDF(_ document: PDFDocument, signatures: [SignatureConfiguration]) async -> PDFDocument? {
        await MainActor.run {
            isProcessing = true
            processingProgress = 0.0
        }
        
        let signedDocument = document.copy() as! PDFDocument
        
        for (index, signature) in signatures.enumerated() {
            await MainActor.run {
                processingProgress = Double(index) / Double(signatures.count)
            }
            
            guard let page = signedDocument.page(at: signature.pageNumber - 1) else { 
                print("❌ Page \(signature.pageNumber) not found")
                continue 
            }
            
            print("📄 Processing signature \(index + 1)/\(signatures.count) on page \(signature.pageNumber)")
            
            // Create signature annotation
            if let annotation = createSignatureAnnotation(from: signature, page: page) {
                page.addAnnotation(annotation)
                print("✅ Added signature annotation to page \(signature.pageNumber)")
            } else {
                print("❌ Failed to create signature annotation for page \(signature.pageNumber)")
            }
        }
        
        await MainActor.run {
            processingProgress = 1.0
            isProcessing = false
        }
        
        return signedDocument
    }
    
    private func createSignatureAnnotation(from config: SignatureConfiguration, page: PDFPage) -> PDFAnnotation? {
        let pageBounds = page.bounds(for: .mediaBox)
        
        // Calculate position based on configuration
        let position = calculateSignaturePosition(config: config, pageBounds: pageBounds)
        
        // Create annotation bounds
        let annotationBounds = CGRect(
            x: position.x,
            y: position.y,
            width: config.size.width,
            height: config.size.height
        )
        
        // Create signature annotation
        let annotation = PDFAnnotation(bounds: annotationBounds, forType: .stamp, withProperties: nil)
        annotation.userName = "Signature"
        
        // Create signature image based on type
        let signatureImage = createSignatureImage(from: config)
        
        if let image = signatureImage {
            print("✅ Created signature image: \(image.size)")
            // Create a custom annotation that draws the signature
            let customAnnotation = CustomSignatureAnnotation(bounds: annotationBounds, signatureImage: image, signatureType: config.signatureType, text: config.text)
            print("✅ Created custom annotation at bounds: \(annotationBounds)")
            return customAnnotation
        } else {
            print("❌ Failed to create signature image")
        }
        
        return annotation
    }
    
    private func createSignatureImage(from config: SignatureConfiguration) -> UIImage? {
        let size = config.size
        let scale: CGFloat = 2.0 // Higher resolution for better quality
        let scaledSize = CGSize(width: size.width * scale, height: size.height * scale)
        
        let renderer = UIGraphicsImageRenderer(size: scaledSize)
        
        return renderer.image { context in
            // Clear background
            UIColor.clear.setFill()
            context.fill(CGRect(origin: .zero, size: scaledSize))
            
            // Scale the context for higher resolution
            context.cgContext.scaleBy(x: scale, y: scale)
            
            switch config.signatureType {
            case .drawn:
                // Draw signature strokes
                if let pathData = config.drawnPathData,
                   let strokes = try? JSONDecoder().decode([Stroke].self, from: pathData) {
                    UIColor.black.setStroke()
                    context.cgContext.setLineWidth(4) // Slightly thicker for better visibility
                    context.cgContext.setLineCap(.round)
                    context.cgContext.setLineJoin(.round)
                    
                    for stroke in strokes {
                        if stroke.points.count > 1 {
                            context.cgContext.move(to: stroke.points[0])
                            for i in 1..<stroke.points.count {
                                context.cgContext.addLine(to: stroke.points[i])
                            }
                            context.cgContext.strokePath()
                        }
                    }
                    print("✅ Drawn signature rendered with \(strokes.count) strokes")
                } else {
                    print("❌ No stroke data found for drawn signature")
                }
            case .typed:
                // Draw typed text
                let text = config.text.isEmpty ? "Signature" : config.text
                let font = UIFont(name: config.fontName, size: config.fontSize) ?? UIFont.systemFont(ofSize: config.fontSize)
                let color = UIColor(hex: config.color) ?? UIColor.black
                
                let attributes: [NSAttributedString.Key: Any] = [
                    .font: font,
                    .foregroundColor: color
                ]
                
                let attributedString = NSAttributedString(string: text, attributes: attributes)
                let textSize = attributedString.size()
                let textRect = CGRect(
                    x: (size.width - textSize.width) / 2,
                    y: (size.height - textSize.height) / 2,
                    width: textSize.width,
                    height: textSize.height
                )
                
                attributedString.draw(in: textRect)
                print("✅ Typed signature rendered: '\(text)'")
            case .image:
                // Draw image signature
                if let imageData = config.imageData,
                   let image = UIImage(data: imageData) {
                    image.draw(in: CGRect(origin: .zero, size: size))
                    print("✅ Image signature rendered")
                } else {
                    print("❌ No image data found for image signature")
                }
            }
        }
    }
    
    private func calculateSignaturePosition(config: SignatureConfiguration, pageBounds: CGRect) -> CGPoint {
        let margin: CGFloat = 20
        
        switch config.position {
        case .bottomLeft:
            return CGPoint(x: margin, y: margin)
        case .bottomRight:
            return CGPoint(x: pageBounds.width - config.size.width - margin, y: margin)
        case .bottomCenter:
            return CGPoint(x: (pageBounds.width - config.size.width) / 2, y: margin)
        case .topLeft:
            return CGPoint(x: margin, y: pageBounds.height - config.size.height - margin)
        case .topRight:
            return CGPoint(x: pageBounds.width - config.size.width - margin, y: pageBounds.height - config.size.height - margin)
        case .topCenter:
            return CGPoint(x: (pageBounds.width - config.size.width) / 2, y: pageBounds.height - config.size.height - margin)
        case .center:
            return CGPoint(x: (pageBounds.width - config.size.width) / 2, y: (pageBounds.height - config.size.height) / 2)
        case .custom:
            return config.customPosition
        }
    }
}

// MARK: - Custom Signature Annotation
class CustomSignatureAnnotation: PDFAnnotation {
    private let signatureImage: UIImage
    private let signatureType: SignatureType
    private let signatureText: String
    
    init(bounds: CGRect, signatureImage: UIImage, signatureType: SignatureType, text: String) {
        self.signatureImage = signatureImage
        self.signatureType = signatureType
        self.signatureText = text
        super.init(bounds: bounds, forType: .stamp, withProperties: nil)
        self.userName = "Signature"
        self.contents = "Digital Signature"
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func draw(with box: PDFDisplayBox, in context: CGContext) {
        context.saveGState()
        
        // Clear the background
        context.setFillColor(UIColor.clear.cgColor)
        context.fill(bounds)
        
        // Draw signature based on type
        switch signatureType {
        case .drawn:
            // Draw the signature image
            if let cgImage = signatureImage.cgImage {
                context.draw(cgImage, in: bounds)
            }
        case .typed:
            // Draw typed text
            let text = signatureText.isEmpty ? "Signature" : signatureText
            let font = UIFont.systemFont(ofSize: 16)
            let attributes: [NSAttributedString.Key: Any] = [
                .font: font,
                .foregroundColor: UIColor.black
            ]
            let attributedString = NSAttributedString(string: text, attributes: attributes)
            let textSize = attributedString.size()
            let textRect = CGRect(
                x: bounds.midX - textSize.width / 2,
                y: bounds.midY - textSize.height / 2,
                width: textSize.width,
                height: textSize.height
            )
            attributedString.draw(in: textRect)
        case .image:
            // Draw image signature
            if let cgImage = signatureImage.cgImage {
                context.draw(cgImage, in: bounds)
            }
        }
        
        context.restoreGState()
    }
}

// MARK: - UIColor Extension
extension UIColor {
    convenience init?(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            return nil
        }

        self.init(
            red: CGFloat(r) / 255,
            green: CGFloat(g) / 255,
            blue: CGFloat(b) / 255,
            alpha: CGFloat(a) / 255
        )
    }
}
