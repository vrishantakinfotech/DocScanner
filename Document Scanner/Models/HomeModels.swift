//
//  HomeModels.swift
//  Document Scanner
//
//  Created by Jigar on 30/08/25.
//

import Foundation
import SwiftUI

// MARK: - Feature Model
struct FeatureItem: Identifiable, Hashable {
    let id = UUID()
    let title: String
    let systemImageName: String
    let backgroundColor: Color
    let action: FeatureAction
    
    enum FeatureAction {
        case scanCode
        case watermark
        case eSignPDF
        case splitPDF
        case mergePDF
        case protectPDF
        case compressPDF
        case allTools
    }
    
    static let sampleFeatures: [FeatureItem] = [
        FeatureItem(
            title: "Scan Code",
            systemImageName: "qrcode.viewfinder",
            backgroundColor: Constants.Colors.accentOrange,
            action: .scanCode
        ),
        FeatureItem(
            title: "Watermark",
            systemImageName: "photo.badge.plus",
            backgroundColor: Constants.Colors.accentBlue,
            action: .watermark
        ),
        FeatureItem(
            title: "eSign PDF",
            systemImageName: "signature",
            backgroundColor: Constants.Colors.accentPink,
            action: .eSignPDF
        ),
        FeatureItem(
            title: "Split PDF",
            systemImageName: "scissors",
            backgroundColor: Constants.Colors.primaryPurple,
            action: .splitPDF
        ),
        FeatureItem(
            title: "Merge PDF",
            systemImageName: "doc.on.doc",
            backgroundColor: Constants.Colors.accentOrange,
            action: .mergePDF
        ),
        FeatureItem(
            title: "Protect PDF",
            systemImageName: "lock.shield",
            backgroundColor: Constants.Colors.accentBlue,
            action: .protectPDF
        ),
        FeatureItem(
            title: "Compress PDF",
            systemImageName: "arrow.down.circle",
            backgroundColor: Constants.Colors.accentPink,
            action: .compressPDF
        ),
        FeatureItem(
            title: "All Tools",
            systemImageName: "grid.circle",
            backgroundColor: Constants.Colors.primaryPurple,
            action: .allTools
        )
    ]
}

// MARK: - Recent File Model (Legacy - kept for compatibility)
struct RecentFile: Identifiable, Hashable {
    let id = UUID()
    let title: String
    let subtitle: String
    let date: String
    let size: String
    let thumbnailName: String
    
    // Convert SavedFile to RecentFile for compatibility
    init(from savedFile: SavedFile) {
        self.title = savedFile.displayName
        self.subtitle = "\(savedFile.type.rawValue) Document"
        self.date = savedFile.formattedCreatedDate
        self.size = savedFile.formattedFileSize
        self.thumbnailName = savedFile.type.systemImage
    }
    
    static let sampleFiles: [RecentFile] = []
}
