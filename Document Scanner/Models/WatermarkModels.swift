//
//  WatermarkModels.swift
//  Document Scanner
//
//  Created by Jigar on 30/08/25.
//

import Foundation
import UIKit
import SwiftUI

// MARK: - Watermark Type
enum WatermarkType: String, CaseIterable, Codable {
    case text = "Text"
    case image = "Image"
    case logo = "Logo"
    case timestamp = "Timestamp"
    case signature = "Signature"
    
    var systemImage: String {
        switch self {
        case .text:
            return "textformat"
        case .image:
            return "photo"
        case .logo:
            return "building.2"
        case .timestamp:
            return "clock"
        case .signature:
            return "signature"
        }
    }
    
    var displayName: String {
        return self.rawValue
    }
}

// MARK: - Watermark Position
enum WatermarkPosition: String, CaseIterable, Codable {
    case topLeft = "Top Left"
    case topCenter = "Top Center"
    case topRight = "Top Right"
    case centerLeft = "Center Left"
    case center = "Center"
    case centerRight = "Center Right"
    case bottomLeft = "Bottom Left"
    case bottomCenter = "Bottom Center"
    case bottomRight = "Bottom Right"
    case custom = "Custom"
    
    var systemImage: String {
        switch self {
        case .topLeft:
            return "rectangle.topthird.inset.filled"
        case .topCenter:
            return "rectangle.tophalf.inset.filled"
        case .topRight:
            return "rectangle.topthird.inset.filled"
        case .centerLeft:
            return "rectangle.leftthird.inset.filled"
        case .center:
            return "rectangle.center.inset.filled"
        case .centerRight:
            return "rectangle.rightthird.inset.filled"
        case .bottomLeft:
            return "rectangle.bottomthird.inset.filled"
        case .bottomCenter:
            return "rectangle.bottomhalf.inset.filled"
        case .bottomRight:
            return "rectangle.bottomthird.inset.filled"
        case .custom:
            return "hand.draw"
        }
    }
    
    func point(in size: CGSize, with margin: CGFloat = 20) -> CGPoint {
        switch self {
        case .topLeft:
            return CGPoint(x: margin, y: margin)
        case .topCenter:
            return CGPoint(x: size.width / 2, y: margin)
        case .topRight:
            return CGPoint(x: size.width - margin, y: margin)
        case .centerLeft:
            return CGPoint(x: margin, y: size.height / 2)
        case .center:
            return CGPoint(x: size.width / 2, y: size.height / 2)
        case .centerRight:
            return CGPoint(x: size.width - margin, y: size.height / 2)
        case .bottomLeft:
            return CGPoint(x: margin, y: size.height - margin)
        case .bottomCenter:
            return CGPoint(x: size.width / 2, y: size.height - margin)
        case .bottomRight:
            return CGPoint(x: size.width - margin, y: size.height - margin)
        case .custom:
            return CGPoint(x: size.width / 2, y: size.height / 2)
        }
    }
}

// MARK: - Watermark Style
enum WatermarkStyle: String, CaseIterable, Codable {
    case normal = "Normal"
    case outline = "Outline"
    case shadow = "Shadow"
    case embossed = "Embossed"
    case transparent = "Transparent"
    
    var systemImage: String {
        switch self {
        case .normal:
            return "textformat"
        case .outline:
            return "textformat.outline"
        case .shadow:
            return "textformat.shadow"
        case .embossed:
            return "textformat.123"
        case .transparent:
            return "textformat.abc"
        }
    }
}

// MARK: - Watermark Configuration
struct WatermarkConfiguration: Equatable, Codable {
    var id = UUID()
    var type: WatermarkType = .text
    var text: String = "Document Scanner"
    var position: WatermarkPosition = .bottomRight
    var customPosition: CGPoint = CGPoint(x: 0.5, y: 0.5) // Normalized coordinates (0-1)
    var fontSize: CGFloat = 24
    var fontWeight: Font.Weight = .medium
    var color: Color = .white
    var opacity: Double = 0.8
    var rotation: Double = 0 // In degrees
    var style: WatermarkStyle = .shadow
    var image: UIImage?
    var imageSize: CGFloat = 100
    var margin: CGFloat = 20
    
    // Default initializer
    init() {
        // All properties already have default values
    }
    
    // Custom initializer
    init(type: WatermarkType = .text,
         text: String = "Document Scanner",
         position: WatermarkPosition = .bottomRight,
         customPosition: CGPoint = CGPoint(x: 0.5, y: 0.5),
         fontSize: CGFloat = 24,
         fontWeight: Font.Weight = .medium,
         color: Color = .white,
         opacity: Double = 0.8,
         rotation: Double = 0,
         style: WatermarkStyle = .shadow,
         image: UIImage? = nil,
         imageSize: CGFloat = 100,
         margin: CGFloat = 20) {
        
        self.type = type
        self.text = text
        self.position = position
        self.customPosition = customPosition
        self.fontSize = fontSize
        self.fontWeight = fontWeight
        self.color = color
        self.opacity = opacity
        self.rotation = rotation
        self.style = style
        self.image = image
        self.imageSize = imageSize
        self.margin = margin
    }
    
    // Predefined watermark templates
    static let templates: [WatermarkConfiguration] = [
        WatermarkConfiguration(
            type: .text,
            text: "CONFIDENTIAL",
            position: .center,
            fontSize: 48,
            fontWeight: .bold,
            color: .red,
            opacity: 0.3,
            rotation: -45,
            style: .outline
        ),
        WatermarkConfiguration(
            type: .text,
            text: "DRAFT",
            position: .topRight,
            fontSize: 32,
            fontWeight: .heavy,
            color: .orange,
            opacity: 0.7,
            style: .shadow
        ),
        WatermarkConfiguration(
            type: .timestamp,
            text: "Scanned on {date}",
            position: .bottomLeft,
            fontSize: 16,
            fontWeight: .regular,
            color: .gray,
            opacity: 0.8,
            style: .normal
        ),
        WatermarkConfiguration(
            type: .text,
            text: "ProScan",
            position: .bottomRight,
            fontSize: 20,
            fontWeight: .medium,
            color: .blue,
            opacity: 0.6,
            style: .shadow
        ),
        WatermarkConfiguration(
            type: .text,
            text: "SAMPLE",
            position: .center,
            fontSize: 64,
            fontWeight: .black,
            color: .red,
            opacity: 0.2,
            rotation: -30,
            style: .transparent
        )
    ]
    
    var displayName: String {
        switch type {
        case .text:
            return text.isEmpty ? "Text Watermark" : text
        case .timestamp:
            return "Date & Time"
        case .image, .logo:
            return image != nil ? "Custom Image" : "No Image Selected"
        case .signature:
            return "Digital Signature"
        }
    }
    
    func processedText() -> String {
        if type == .timestamp {
            let formatter = DateFormatter()
            formatter.dateStyle = .medium
            formatter.timeStyle = .short
            return text.replacingOccurrences(of: "{date}", with: formatter.string(from: Date()))
        }
        return text
    }
    
    // MARK: - Equatable Conformance
    static func == (lhs: WatermarkConfiguration, rhs: WatermarkConfiguration) -> Bool {
        return lhs.id == rhs.id &&
               lhs.type == rhs.type &&
               lhs.text == rhs.text &&
               lhs.position == rhs.position &&
               lhs.customPosition == rhs.customPosition &&
               lhs.fontSize == rhs.fontSize &&
               lhs.fontWeight == rhs.fontWeight &&
               lhs.color == rhs.color &&
               lhs.opacity == rhs.opacity &&
               lhs.rotation == rhs.rotation &&
               lhs.style == rhs.style &&
               lhs.imageSize == rhs.imageSize &&
               lhs.margin == rhs.margin &&
               lhs.image?.pngData() == rhs.image?.pngData() // Compare image data
    }
    
    // MARK: - Codable Implementation
    enum CodingKeys: String, CodingKey {
        case id, type, text, position, customPosition, fontSize, fontWeight
        case colorRed, colorGreen, colorBlue, colorAlpha
        case opacity, rotation, style, imageData, imageSize, margin
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        id = try container.decode(UUID.self, forKey: .id)
        type = try container.decode(WatermarkType.self, forKey: .type)
        text = try container.decode(String.self, forKey: .text)
        position = try container.decode(WatermarkPosition.self, forKey: .position)
        customPosition = try container.decode(CGPoint.self, forKey: .customPosition)
        fontSize = try container.decode(CGFloat.self, forKey: .fontSize)
        fontWeight = try container.decode(Font.Weight.self, forKey: .fontWeight)
        
        // Decode Color from RGBA components
        let red = try container.decode(Double.self, forKey: .colorRed)
        let green = try container.decode(Double.self, forKey: .colorGreen)
        let blue = try container.decode(Double.self, forKey: .colorBlue)
        let alpha = try container.decode(Double.self, forKey: .colorAlpha)
        color = Color(.sRGB, red: red, green: green, blue: blue, opacity: alpha)
        
        opacity = try container.decode(Double.self, forKey: .opacity)
        rotation = try container.decode(Double.self, forKey: .rotation)
        style = try container.decode(WatermarkStyle.self, forKey: .style)
        imageSize = try container.decode(CGFloat.self, forKey: .imageSize)
        margin = try container.decode(CGFloat.self, forKey: .margin)
        
        // Decode UIImage from Data
        if let imageData = try container.decodeIfPresent(Data.self, forKey: .imageData) {
            image = UIImage(data: imageData)
        } else {
            image = nil
        }
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        try container.encode(id, forKey: .id)
        try container.encode(type, forKey: .type)
        try container.encode(text, forKey: .text)
        try container.encode(position, forKey: .position)
        try container.encode(customPosition, forKey: .customPosition)
        try container.encode(fontSize, forKey: .fontSize)
        try container.encode(fontWeight, forKey: .fontWeight)
        
        // Encode Color as RGBA components
        let uiColor = UIColor(color)
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        uiColor.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        try container.encode(Double(red), forKey: .colorRed)
        try container.encode(Double(green), forKey: .colorGreen)
        try container.encode(Double(blue), forKey: .colorBlue)
        try container.encode(Double(alpha), forKey: .colorAlpha)
        
        try container.encode(opacity, forKey: .opacity)
        try container.encode(rotation, forKey: .rotation)
        try container.encode(style, forKey: .style)
        try container.encode(imageSize, forKey: .imageSize)
        try container.encode(margin, forKey: .margin)
        
        // Encode UIImage as Data
        if let image = image, let imageData = image.pngData() {
            try container.encode(imageData, forKey: .imageData)
        }
    }
}

// MARK: - Watermark Manager
class WatermarkManager: ObservableObject {
    @Published var configurations: [WatermarkConfiguration] = []
    @Published var selectedConfiguration: WatermarkConfiguration?
    @Published var isEnabled: Bool = false
    
    init() {
        // Load default templates
        configurations = WatermarkConfiguration.templates
        selectedConfiguration = configurations.first
    }
    
    func addConfiguration(_ config: WatermarkConfiguration) {
        configurations.append(config)
    }
    
    func removeConfiguration(at index: Int) {
        guard index < configurations.count else { return }
        configurations.remove(at: index)
    }
    
    func updateConfiguration(_ config: WatermarkConfiguration) {
        if let index = configurations.firstIndex(where: { $0.id == config.id }) {
            configurations[index] = config
        }
    }
    
    func applyWatermark(to image: UIImage, with config: WatermarkConfiguration) -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: image.size)
        
        return renderer.image { context in
            // Draw the original image
            image.draw(in: CGRect(origin: .zero, size: image.size))
            
            // Apply watermark based on type
            switch config.type {
            case .text, .timestamp:
                drawTextWatermark(in: context.cgContext, imageSize: image.size, config: config)
            case .image, .logo:
                if let watermarkImage = config.image {
                    drawImageWatermark(in: context.cgContext, imageSize: image.size, watermarkImage: watermarkImage, config: config)
                }
            case .signature:
                drawSignatureWatermark(in: context.cgContext, imageSize: image.size, config: config)
            }
        }
    }
    
    private func drawTextWatermark(in context: CGContext, imageSize: CGSize, config: WatermarkConfiguration) {
        let text = config.processedText()
        guard !text.isEmpty else { return }
        
        // Configure text attributes
        let attributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: config.fontSize, weight: config.fontWeight.uiFontWeight),
            .foregroundColor: UIColor(config.color.opacity(config.opacity))
        ]
        
        let attributedString = NSAttributedString(string: text, attributes: attributes)
        let textSize = attributedString.size()
        
        // Calculate position
        let position = config.position == .custom ? 
            CGPoint(x: config.customPosition.x * imageSize.width, y: config.customPosition.y * imageSize.height) :
            config.position.point(in: imageSize, with: config.margin)
        
        // Adjust position based on text alignment
        let adjustedPosition = adjustPositionForAlignment(position: position, textSize: textSize, imageSize: imageSize, config: config)
        
        // Save context state
        context.saveGState()
        
        // Apply rotation if needed
        if config.rotation != 0 {
            context.translateBy(x: adjustedPosition.x + textSize.width / 2, y: adjustedPosition.y + textSize.height / 2)
            context.rotate(by: config.rotation * .pi / 180)
            context.translateBy(x: -textSize.width / 2, y: -textSize.height / 2)
            
            // Draw text with style effects
            drawStyledText(attributedString, at: CGPoint.zero, style: config.style, context: context)
        } else {
            // Draw text with style effects
            drawStyledText(attributedString, at: adjustedPosition, style: config.style, context: context)
        }
        
        // Restore context state
        context.restoreGState()
    }
    
    private func drawStyledText(_ attributedString: NSAttributedString, at position: CGPoint, style: WatermarkStyle, context: CGContext) {
        let textRect = CGRect(origin: position, size: attributedString.size())
        
        switch style {
        case .normal:
            attributedString.draw(in: textRect)
            
        case .outline:
            // Draw outline first
            context.setLineWidth(2.0)
            context.setLineJoin(.round)
            context.setTextDrawingMode(.stroke)
            attributedString.draw(in: textRect)
            
            // Then draw filled text
            context.setTextDrawingMode(.fill)
            attributedString.draw(in: textRect)
            
        case .shadow:
            // Draw shadow first
            context.saveGState()
            context.setShadow(offset: CGSize(width: 2, height: 2), blur: 4.0, color: UIColor.black.withAlphaComponent(0.5).cgColor)
            attributedString.draw(in: textRect)
            context.restoreGState()
            
        case .embossed:
            // Draw embossed effect
            context.saveGState()
            context.setShadow(offset: CGSize(width: 1, height: 1), blur: 0, color: UIColor.white.withAlphaComponent(0.8).cgColor)
            attributedString.draw(in: textRect)
            context.restoreGState()
            
        case .transparent:
            // Draw with reduced opacity
            context.saveGState()
            context.setAlpha(0.3)
            attributedString.draw(in: textRect)
            context.restoreGState()
        }
    }
    
    private func drawImageWatermark(in context: CGContext, imageSize: CGSize, watermarkImage: UIImage, config: WatermarkConfiguration) {
        let watermarkSize = CGSize(width: config.imageSize, height: config.imageSize * (watermarkImage.size.height / watermarkImage.size.width))
        
        let position = config.position == .custom ? 
            CGPoint(x: config.customPosition.x * imageSize.width, y: config.customPosition.y * imageSize.height) :
            config.position.point(in: imageSize, with: config.margin)
        
        let adjustedPosition = adjustPositionForAlignment(position: position, textSize: watermarkSize, imageSize: imageSize, config: config)
        let watermarkRect = CGRect(origin: adjustedPosition, size: watermarkSize)
        
        context.saveGState()
        context.setAlpha(config.opacity)
        
        if config.rotation != 0 {
            context.translateBy(x: watermarkRect.midX, y: watermarkRect.midY)
            context.rotate(by: config.rotation * .pi / 180)
            context.translateBy(x: -watermarkRect.width / 2, y: -watermarkRect.height / 2)
            watermarkImage.draw(in: CGRect(origin: .zero, size: watermarkSize))
        } else {
            watermarkImage.draw(in: watermarkRect)
        }
        
        context.restoreGState()
    }
    
    private func drawSignatureWatermark(in context: CGContext, imageSize: CGSize, config: WatermarkConfiguration) {
        // For now, treat signature as text watermark
        // In a real implementation, you might have a signature image or path
        let signatureConfig = WatermarkConfiguration(
            type: .text,
            text: "Digitally Signed",
            position: config.position,
            customPosition: config.customPosition,
            fontSize: config.fontSize,
            fontWeight: .medium,
            color: config.color,
            opacity: config.opacity,
            rotation: config.rotation,
            style: .outline
        )
        drawTextWatermark(in: context, imageSize: imageSize, config: signatureConfig)
    }
    
    private func adjustPositionForAlignment(position: CGPoint, textSize: CGSize, imageSize: CGSize, config: WatermarkConfiguration) -> CGPoint {
        var adjustedPosition = position
        
        switch config.position {
        case .topCenter, .center, .bottomCenter:
            adjustedPosition.x -= textSize.width / 2
        case .topRight, .centerRight, .bottomRight:
            adjustedPosition.x -= textSize.width
        default:
            break
        }
        
        switch config.position {
        case .centerLeft, .center, .centerRight:
            adjustedPosition.y -= textSize.height / 2
        case .bottomLeft, .bottomCenter, .bottomRight:
            adjustedPosition.y -= textSize.height
        default:
            break
        }
        
        // Ensure watermark stays within image bounds
        adjustedPosition.x = max(0, min(adjustedPosition.x, imageSize.width - textSize.width))
        adjustedPosition.y = max(0, min(adjustedPosition.y, imageSize.height - textSize.height))
        
        return adjustedPosition
    }
}

// MARK: - Font Weight Extension
extension Font.Weight {
    var uiFontWeight: UIFont.Weight {
        switch self {
        case .ultraLight:
            return .ultraLight
        case .thin:
            return .thin
        case .light:
            return .light
        case .regular:
            return .regular
        case .medium:
            return .medium
        case .semibold:
            return .semibold
        case .bold:
            return .bold
        case .heavy:
            return .heavy
        case .black:
            return .black
        default:
            return .regular
        }
    }
}

// MARK: - Font Weight Codable
extension Font.Weight: Codable {
    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let rawValue = try container.decode(String.self)
        
        switch rawValue {
        case "ultraLight":
            self = .ultraLight
        case "thin":
            self = .thin
        case "light":
            self = .light
        case "regular":
            self = .regular
        case "medium":
            self = .medium
        case "semibold":
            self = .semibold
        case "bold":
            self = .bold
        case "heavy":
            self = .heavy
        case "black":
            self = .black
        default:
            self = .regular
        }
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        
        let stringValue: String
        switch self {
        case .ultraLight:
            stringValue = "ultraLight"
        case .thin:
            stringValue = "thin"
        case .light:
            stringValue = "light"
        case .regular:
            stringValue = "regular"
        case .medium:
            stringValue = "medium"
        case .semibold:
            stringValue = "semibold"
        case .bold:
            stringValue = "bold"
        case .heavy:
            stringValue = "heavy"
        case .black:
            stringValue = "black"
        default:
            stringValue = "regular"
        }
        
        try container.encode(stringValue)
    }
}
