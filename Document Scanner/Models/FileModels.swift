//
//  FileModels.swift
//  Document Scanner
//
//  Created by Jigar on 30/08/25.
//

import Foundation
import UIKit
import PDFKit
import SwiftUI

// MARK: - File Type
enum FileType: String, CaseIterable, Codable {
    case pdf = "PDF"
    case image = "Image"
    case scan = "Scan"
    
    var systemImage: String {
        switch self {
        case .pdf:
            return "doc.text.fill"
        case .image:
            return "photo.fill"
        case .scan:
            return "doc.viewfinder.fill"
        }
    }
    
    var color: String {
        switch self {
        case .pdf:
            return "accentBlue"
        case .image:
            return "accentOrange"
        case .scan:
            return "primaryPurple"
        }
    }
}

// MARK: - File Status
enum FileStatus: String, CaseIterable, Codable {
    case processing = "Processing"
    case completed = "Completed"
    case failed = "Failed"
    
    var systemImage: String {
        switch self {
        case .processing:
            return "clock.fill"
        case .completed:
            return "checkmark.circle.fill"
        case .failed:
            return "exclamationmark.triangle.fill"
        }
    }
    
    var color: String {
        switch self {
        case .processing:
            return "accentOrange"
        case .completed:
            return "accentGreen"
        case .failed:
            return "accentRed"
        }
    }
}

// MARK: - Saved File Model
struct SavedFile: Identifiable, Codable {
    var id = UUID()
    var name: String
    var originalName: String
    var type: FileType
    var status: FileStatus
    var fileURL: URL
    var thumbnailData: Data?
    var fileSize: Int64
    var pageCount: Int?
    var hasWatermark: Bool
    var watermarkConfiguration: WatermarkConfiguration?
    let createdDate: Date
    var modifiedDate: Date
    var tags: [String]
    var isFavorite: Bool
    
    init(name: String, type: FileType, fileURL: URL, fileSize: Int64) {
        self.name = name
        self.originalName = name
        self.type = type
        self.status = .completed
        self.fileURL = fileURL
        self.fileSize = fileSize
        self.pageCount = nil
        self.hasWatermark = false
        self.watermarkConfiguration = nil
        self.createdDate = Date()
        self.modifiedDate = Date()
        self.tags = []
        self.isFavorite = false
    }
    
    var formattedFileSize: String {
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useKB, .useMB]
        formatter.countStyle = .file
        return formatter.string(fromByteCount: fileSize)
    }
    
    var formattedCreatedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: createdDate)
    }
    
    var formattedModifiedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: modifiedDate)
    }
    
    var displayName: String {
        return name.isEmpty ? originalName : name
    }
    
    // MARK: - Codable Implementation
    enum CodingKeys: String, CodingKey {
        case id, name, originalName, type, status
        case fileURLString, thumbnailData, fileSize, pageCount
        case hasWatermark, watermarkConfiguration
        case createdDate, modifiedDate, tags, isFavorite
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        id = try container.decode(UUID.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        originalName = try container.decode(String.self, forKey: .originalName)
        type = try container.decode(FileType.self, forKey: .type)
        status = try container.decode(FileStatus.self, forKey: .status)
        
        // Decode URL from string
        let urlString = try container.decode(String.self, forKey: .fileURLString)
        fileURL = URL(fileURLWithPath: urlString)
        
        thumbnailData = try container.decodeIfPresent(Data.self, forKey: .thumbnailData)
        fileSize = try container.decode(Int64.self, forKey: .fileSize)
        pageCount = try container.decodeIfPresent(Int.self, forKey: .pageCount)
        hasWatermark = try container.decode(Bool.self, forKey: .hasWatermark)
        watermarkConfiguration = try container.decodeIfPresent(WatermarkConfiguration.self, forKey: .watermarkConfiguration)
        createdDate = try container.decode(Date.self, forKey: .createdDate)
        modifiedDate = try container.decode(Date.self, forKey: .modifiedDate)
        tags = try container.decode([String].self, forKey: .tags)
        isFavorite = try container.decode(Bool.self, forKey: .isFavorite)
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        try container.encode(id, forKey: .id)
        try container.encode(name, forKey: .name)
        try container.encode(originalName, forKey: .originalName)
        try container.encode(type, forKey: .type)
        try container.encode(status, forKey: .status)
        
        // Encode URL as string
        try container.encode(fileURL.path, forKey: .fileURLString)
        
        try container.encodeIfPresent(thumbnailData, forKey: .thumbnailData)
        try container.encode(fileSize, forKey: .fileSize)
        try container.encodeIfPresent(pageCount, forKey: .pageCount)
        try container.encode(hasWatermark, forKey: .hasWatermark)
        try container.encodeIfPresent(watermarkConfiguration, forKey: .watermarkConfiguration)
        try container.encode(createdDate, forKey: .createdDate)
        try container.encode(modifiedDate, forKey: .modifiedDate)
        try container.encode(tags, forKey: .tags)
        try container.encode(isFavorite, forKey: .isFavorite)
    }
}

// MARK: - File Filter Options
enum FileFilter: String, CaseIterable {
    case all = "All Files"
    case pdf = "PDF Documents"
    case images = "Images"
    case scans = "Scanned Documents"
    case watermarked = "Watermarked"
    case favorites = "Favorites"
    case recent = "Recent"
    
    var systemImage: String {
        switch self {
        case .all:
            return "doc.on.doc"
        case .pdf:
            return "doc.text.fill"
        case .images:
            return "photo.on.rectangle"
        case .scans:
            return "doc.viewfinder"
        case .watermarked:
            return "photo.badge.plus"
        case .favorites:
            return "heart.fill"
        case .recent:
            return "clock.fill"
        }
    }
    
    func matches(_ file: SavedFile) -> Bool {
        switch self {
        case .all:
            return true
        case .pdf:
            return file.type == .pdf
        case .images:
            return file.type == .image
        case .scans:
            return file.type == .scan
        case .watermarked:
            return file.hasWatermark
        case .favorites:
            return file.isFavorite
        case .recent:
            return Calendar.current.isDateInToday(file.createdDate) || 
                   Calendar.current.isDateInYesterday(file.createdDate)
        }
    }
}

// MARK: - Sort Options
enum FileSortOption: String, CaseIterable {
    case nameAscending = "Name (A-Z)"
    case nameDescending = "Name (Z-A)"
    case dateNewest = "Date (Newest)"
    case dateOldest = "Date (Oldest)"
    case sizeSmallest = "Size (Smallest)"
    case sizeLargest = "Size (Largest)"
    case typeAscending = "Type (A-Z)"
    
    var systemImage: String {
        switch self {
        case .nameAscending, .nameDescending:
            return "textformat.abc"
        case .dateNewest, .dateOldest:
            return "calendar"
        case .sizeSmallest, .sizeLargest:
            return "arrow.up.arrow.down"
        case .typeAscending:
            return "folder"
        }
    }
    
    func sort(_ files: [SavedFile]) -> [SavedFile] {
        switch self {
        case .nameAscending:
            return files.sorted { $0.displayName.localizedCaseInsensitiveCompare($1.displayName) == .orderedAscending }
        case .nameDescending:
            return files.sorted { $0.displayName.localizedCaseInsensitiveCompare($1.displayName) == .orderedDescending }
        case .dateNewest:
            return files.sorted { $0.createdDate > $1.createdDate }
        case .dateOldest:
            return files.sorted { $0.createdDate < $1.createdDate }
        case .sizeSmallest:
            return files.sorted { $0.fileSize < $1.fileSize }
        case .sizeLargest:
            return files.sorted { $0.fileSize > $1.fileSize }
        case .typeAscending:
            return files.sorted { $0.type.rawValue.localizedCaseInsensitiveCompare($1.type.rawValue) == .orderedAscending }
        }
    }
}

// MARK: - File Manager
class FileManager_Custom: ObservableObject {
    @Published var savedFiles: [SavedFile] = []
    @Published var isLoading = false
    
    private let userDefaults = UserDefaults.standard
    private let filesKey = "SavedFiles"
    
    init() {
        loadFiles()
    }
    
    // MARK: - File Operations
    func saveFile(_ file: SavedFile) {
        if let index = savedFiles.firstIndex(where: { $0.id == file.id }) {
            savedFiles[index] = file
        } else {
            savedFiles.insert(file, at: 0) // Add to beginning for recent files
        }
        persistFiles()
    }
    
    func deleteFile(_ file: SavedFile) {
        // Remove from array
        savedFiles.removeAll { $0.id == file.id }
        
        // Delete actual file
        do {
            try FileManager.default.removeItem(at: file.fileURL)
        } catch {
            print("Error deleting file: \(error)")
        }
        
        persistFiles()
    }
    
    func toggleFavorite(_ file: SavedFile) {
        if let index = savedFiles.firstIndex(where: { $0.id == file.id }) {
            savedFiles[index].isFavorite.toggle()
            savedFiles[index].modifiedDate = Date()
            persistFiles()
        }
    }
    
    func renameFile(_ file: SavedFile, newName: String) {
        if let index = savedFiles.firstIndex(where: { $0.id == file.id }) {
            savedFiles[index].name = newName
            savedFiles[index].modifiedDate = Date()
            persistFiles()
        }
    }
    
    func addTag(_ file: SavedFile, tag: String) {
        if let index = savedFiles.firstIndex(where: { $0.id == file.id }) {
            if !savedFiles[index].tags.contains(tag) {
                savedFiles[index].tags.append(tag)
                savedFiles[index].modifiedDate = Date()
                persistFiles()
            }
        }
    }
    
    func removeTag(_ file: SavedFile, tag: String) {
        if let index = savedFiles.firstIndex(where: { $0.id == file.id }) {
            savedFiles[index].tags.removeAll { $0 == tag }
            savedFiles[index].modifiedDate = Date()
            persistFiles()
        }
    }
    
    // MARK: - File Creation Helpers
    func createFileFromPDF(url: URL, name: String? = nil, watermarkConfig: WatermarkConfiguration? = nil) -> SavedFile? {
        guard let document = PDFDocument(url: url) else { return nil }
        
        do {
            let fileSize = try FileManager.default.attributesOfItem(atPath: url.path)[.size] as? Int64 ?? 0
            
            var file = SavedFile(
                name: name ?? url.deletingPathExtension().lastPathComponent,
                type: .pdf,
                fileURL: url,
                fileSize: fileSize
            )
            
            file.pageCount = document.pageCount
            file.hasWatermark = watermarkConfig != nil
            file.watermarkConfiguration = watermarkConfig
            file.thumbnailData = generatePDFThumbnail(document: document)
            
            return file
        } catch {
            print("Error getting file attributes: \(error)")
            return nil
        }
    }
    
    func createFileFromImage(url: URL, name: String? = nil) -> SavedFile? {
        do {
            let fileSize = try FileManager.default.attributesOfItem(atPath: url.path)[.size] as? Int64 ?? 0
            
            var file = SavedFile(
                name: name ?? url.deletingPathExtension().lastPathComponent,
                type: .image,
                fileURL: url,
                fileSize: fileSize
            )
            
            if let image = UIImage(contentsOfFile: url.path) {
                file.thumbnailData = generateImageThumbnail(image: image)
            }
            
            return file
        } catch {
            print("Error getting file attributes: \(error)")
            return nil
        }
    }
    
    // MARK: - Search and Filter
    func searchFiles(query: String, filter: FileFilter = .all, sortOption: FileSortOption = .dateNewest) -> [SavedFile] {
        var filteredFiles = savedFiles
        
        // Apply filter
        if filter != .all {
            filteredFiles = filteredFiles.filter { filter.matches($0) }
        }
        
        // Apply search query
        if !query.isEmpty {
            filteredFiles = filteredFiles.filter { file in
                file.displayName.localizedCaseInsensitiveContains(query) ||
                file.tags.contains { $0.localizedCaseInsensitiveContains(query) }
            }
        }
        
        // Apply sort
        return sortOption.sort(filteredFiles)
    }
    
    // MARK: - Recent Files
    func getRecentFiles(limit: Int = 5) -> [SavedFile] {
        return Array(savedFiles.prefix(limit))
    }
    
    // MARK: - Persistence
    private func persistFiles() {
        do {
            let data = try JSONEncoder().encode(savedFiles)
            userDefaults.set(data, forKey: filesKey)
        } catch {
            print("Error saving files: \(error)")
        }
    }
    
    private func loadFiles() {
        guard let data = userDefaults.data(forKey: filesKey) else { return }
        
        do {
            savedFiles = try JSONDecoder().decode([SavedFile].self, from: data)
        } catch {
            print("Error loading files: \(error)")
        }
    }
    
    // MARK: - Thumbnail Generation
    private func generatePDFThumbnail(document: PDFDocument) -> Data? {
        guard let firstPage = document.page(at: 0) else { return nil }
        
        let pageRect = firstPage.bounds(for: .mediaBox)
        let thumbnailSize = CGSize(width: 150, height: 150 * (pageRect.height / pageRect.width))
        
        let renderer = UIGraphicsImageRenderer(size: thumbnailSize)
        let image = renderer.image { context in
            UIColor.white.setFill()
            context.fill(CGRect(origin: .zero, size: thumbnailSize))
            
            context.cgContext.scaleBy(x: thumbnailSize.width / pageRect.width, 
                                    y: thumbnailSize.height / pageRect.height)
            context.cgContext.translateBy(x: 0, y: pageRect.height)
            context.cgContext.scaleBy(x: 1, y: -1)
            
            firstPage.draw(with: .mediaBox, to: context.cgContext)
        }
        
        return image.jpegData(compressionQuality: 0.7)
    }
    
    private func generateImageThumbnail(image: UIImage) -> Data? {
        let thumbnailSize = CGSize(width: 150, height: 150)
        let renderer = UIGraphicsImageRenderer(size: thumbnailSize)
        
        let thumbnail = renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: thumbnailSize))
        }
        
        return thumbnail.jpegData(compressionQuality: 0.7)
    }
}

// MARK: - Constants Extension
extension Constants.Colors {
    static let accentGreen = Color.green
    static let accentRed = Color.red
}
