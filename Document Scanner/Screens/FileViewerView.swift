//
//  FileViewerView.swift
//  Document Scanner
//
//  Created by Jigar on 30/08/25.
//

import SwiftUI
import PDFKit

struct FileViewerView: View {
    let file: SavedFile
    let fileManager: FileManager_Custom
    
    @State private var pdfDocument: PDFDocument?
    @State private var currentPageIndex: Int = 0
    @State private var showingShareSheet = false
    @State private var showingWatermarkEditor = false
    @State private var showingRenameDialog = false
    @State private var newFileName = ""
    @State private var isLoading = true
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        let _ = print("🎯 FileViewerView body called for file: \(file.displayName)")
        return NavigationView {
            ZStack {
                Color.black.ignoresSafeArea()
                
                if isLoading {
                    loadingView
                } else {
                    VStack(spacing: 0) {
                        // File viewer
                        fileContentView
                        
                        // Control buttons
                        controlButtonsView
                    }
                }
            }
            .navigationTitle(file.displayName)
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(
                leading: Button("Close") {
                    presentationMode.wrappedValue.dismiss()
                },
                trailing: HStack(spacing: 16) {
                    // Favorite button
                    Button(action: {
                        fileManager.toggleFavorite(file)
                    }) {
                        Image(systemName: file.isFavorite ? "heart.fill" : "heart")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(file.isFavorite ? .red : .white)
                    }
                    
                    // Share button
                    Button(action: {
                        showingShareSheet = true
                    }) {
                        Image(systemName: "square.and.arrow.up")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(.white)
                    }
                    
                    // More options menu
                    Menu {
                        Button(action: {
                            newFileName = file.displayName
                            showingRenameDialog = true
                        }) {
                            Label("Rename", systemImage: "pencil")
                        }
                        
                        if file.type == .pdf {
                            Button(action: {
                                showingWatermarkEditor = true
                            }) {
                                Label(file.hasWatermark ? "Edit Watermark" : "Add Watermark", 
                                      systemImage: "photo.badge.plus")
                            }
                        }
                        
                        Divider()
                        
                        Button(action: {
                            deleteFile()
                        }) {
                            Label("Delete", systemImage: "trash")
                        }
                        .foregroundColor(.red)
                        
                    } label: {
                        Image(systemName: "ellipsis")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(.white)
                    }
                }
            )
        }
        .sheet(isPresented: $showingShareSheet) {
            ShareSheet(items: [file.fileURL])
        }
        .sheet(isPresented: $showingWatermarkEditor) {
            if let document = pdfDocument {
                PDFWatermarkEditorView(
                    pdfDocument: document,
                    currentPage: currentPageIndex,
                    watermarkManager: WatermarkManager()
                ) { config in
                    applyWatermarkToFile(config)
                }
            }
        }
        .alert("Rename File", isPresented: $showingRenameDialog) {
            TextField("File name", text: $newFileName)
            Button("Cancel", role: .cancel) { }
            Button("Rename") {
                if !newFileName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    fileManager.renameFile(file, newName: newFileName)
                }
            }
        } message: {
            Text("Enter a new name for the file")
        }
        .onAppear {
            print("📱 FileViewerView onAppear called for: \(file.displayName)")
            loadFileContent()
        }
    }
    
    // MARK: - Loading View
    private var loadingView: some View {
        VStack(spacing: 16) {
            ProgressView()
                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                .scaleEffect(1.2)
            
            Text("Loading \(file.type.rawValue.lowercased())...")
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.white)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - File Content View
    private var fileContentView: some View {
        GeometryReader { geometry in
            switch file.type {
            case .pdf:
                if let document = pdfDocument {
                    // Simple PDF display using PDFView directly
                    PDFViewWrapper(document: document, currentPage: $currentPageIndex)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    VStack(spacing: 16) {
                        Image(systemName: "doc.text")
                            .font(.system(size: 48, weight: .medium))
                            .foregroundColor(.white)
                        
                        Text("PDF Not Loaded")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                        
                        Text("Unable to load the PDF document. The file may be corrupted or inaccessible.")
                            .font(.system(size: 14))
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 32)
                        
                        Button("Retry") {
                            isLoading = true
                            loadFileContent()
                        }
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.white)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 12)
                        .background(Color.blue)
                        .cornerRadius(8)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                
            case .image, .scan:
                if let imageData = try? Data(contentsOf: file.fileURL),
                   let image = UIImage(data: imageData) {
                    ScrollView([.horizontal, .vertical]) {
                        Image(uiImage: image)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(maxWidth: geometry.size.width, maxHeight: geometry.size.height)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    errorView
                }
            }
        }
    }
    
    // MARK: - Error View
    private var errorView: some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 48, weight: .medium))
                .foregroundColor(.red)
            
            Text("Unable to load file")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
            
            Text("The file may be corrupted or in an unsupported format")
                .font(.system(size: 14))
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - Control Buttons View
    private var controlButtonsView: some View {
        VStack(spacing: 16) {
            // Page navigation (for PDFs)
            if let document = pdfDocument, document.pageCount > 1 {
                HStack(spacing: 20) {
                    Button(action: {
                        if currentPageIndex > 0 {
                            currentPageIndex -= 1
                        }
                    }) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 20, weight: .medium))
                            .foregroundColor(currentPageIndex > 0 ? .white : .gray)
                            .frame(width: 44, height: 44)
                            .background(Circle().fill(Color.black.opacity(0.5)))
                    }
                    .disabled(currentPageIndex <= 0)
                    
                    Text("Page \(currentPageIndex + 1) of \(document.pageCount)")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.white)
                    
                    Button(action: {
                        if currentPageIndex < document.pageCount - 1 {
                            currentPageIndex += 1
                        }
                    }) {
                        Image(systemName: "chevron.right")
                            .font(.system(size: 20, weight: .medium))
                            .foregroundColor(currentPageIndex < document.pageCount - 1 ? .white : .gray)
                            .frame(width: 44, height: 44)
                            .background(Circle().fill(Color.black.opacity(0.5)))
                    }
                    .disabled(currentPageIndex >= document.pageCount - 1)
                }
            }
            
            // File info
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(file.type.rawValue)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.white)
                        
                        if let pageCount = file.pageCount {
                            Text("• \(pageCount) page\(pageCount == 1 ? "" : "s")")
                                .font(.system(size: 14))
                                .foregroundColor(.gray)
                        }
                        
                        if file.hasWatermark {
                            Image(systemName: "photo.badge.plus")
                                .font(.system(size: 12))
                                .foregroundColor(Constants.Colors.primaryPurple)
                        }
                    }
                    
                    HStack {
                        Text(file.formattedFileSize)
                            .font(.system(size: 12))
                            .foregroundColor(.gray)
                        
                        Text("• \(file.formattedCreatedDate)")
                            .font(.system(size: 12))
                            .foregroundColor(.gray)
                    }
                }
                
                Spacer()
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 20)
        .background(
            Rectangle()
                .fill(Color.black.opacity(0.8))
                .blur(radius: 20)
        )
    }
    
    // MARK: - Helper Methods
    private func loadFileContent() {
        print("🔍 Starting file load process...")
        print("📁 File details:")
        print("   - Name: \(file.displayName)")
        print("   - Type: \(file.type.rawValue)")
        print("   - URL: \(file.fileURL)")
        print("   - File exists: \(FileManager.default.fileExists(atPath: file.fileURL.path))")
        
        DispatchQueue.global(qos: .userInitiated).async {
            if file.type == .pdf {
                print("📄 Loading PDF from URL: \(file.fileURL)")
                
                // Check file accessibility
                let fileExists = FileManager.default.fileExists(atPath: file.fileURL.path)
                print("📂 File exists check: \(fileExists)")
                print("🔗 Full file path: \(file.fileURL.path)")
                print("📁 File directory: \(file.fileURL.deletingLastPathComponent().path)")
                
                if !fileExists {
                    print("❌ File does not exist at path: \(file.fileURL.path)")
                    print("🔍 Checking if directory exists: \(FileManager.default.fileExists(atPath: file.fileURL.deletingLastPathComponent().path))")
                    
                    // List files in the directory to see what's there
                    do {
                        let directoryContents = try FileManager.default.contentsOfDirectory(atPath: file.fileURL.deletingLastPathComponent().path)
                        print("📂 Directory contents: \(directoryContents)")
                        
                        // Try to find a file with similar name
                        let fileName = file.fileURL.lastPathComponent
                        let similarFiles = directoryContents.filter { $0.contains(fileName.components(separatedBy: ".").first ?? "") }
                        print("🔍 Similar files found: \(similarFiles)")
                        
                        if let similarFile = similarFiles.first {
                            let newPath = file.fileURL.deletingLastPathComponent().appendingPathComponent(similarFile)
                            print("🔄 Trying alternative path: \(newPath.path)")
                            
                            // Try to load from alternative path
                            if let altDocument = PDFDocument(url: newPath) {
                                print("✅ Found file at alternative path!")
                                DispatchQueue.main.async {
                                    self.pdfDocument = altDocument
                                    self.isLoading = false
                                }
                                return
                            }
                        }
                    } catch {
                        print("❌ Error listing directory contents: \(error)")
                    }
                    
                    DispatchQueue.main.async {
                        self.isLoading = false
                    }
                    return
                }
                
                // Check file permissions
                do {
                    let attributes = try FileManager.default.attributesOfItem(atPath: file.fileURL.path)
                    print("📊 File attributes: \(attributes)")
                    print("📏 File size: \(attributes[.size] ?? "unknown")")
                } catch {
                    print("❌ Error reading file attributes: \(error)")
                }
                
                // Try to load PDF
                let document = PDFDocument(url: file.fileURL)
                
                DispatchQueue.main.async {
                    if let document = document {
                        print("✅ PDF loaded successfully!")
                        print("📄 Page count: \(document.pageCount)")
                        print("📏 Document bounds: \(document.page(at: 0)?.bounds(for: .mediaBox) ?? CGRect.zero)")
                        self.pdfDocument = document
                    } else {
                        print("❌ Failed to load PDF document")
                        print("🔍 Possible causes:")
                        print("   - File is corrupted")
                        print("   - File is not a valid PDF")
                        print("   - File is password protected")
                        print("   - File is in an unsupported format")
                    }
                    self.isLoading = false
                }
            } else {
                print("🖼️ Loading image file from URL: \(file.fileURL)")
                
                let fileExists = FileManager.default.fileExists(atPath: file.fileURL.path)
                print("📂 Image file exists: \(fileExists)")
                
                DispatchQueue.main.async {
                    self.isLoading = false
                }
            }
        }
    }
    
    private func applyWatermarkToFile(_ config: WatermarkConfiguration) {
        // This would update the file with watermark
        // For now, just update the file record
        var updatedFile = file
        updatedFile.hasWatermark = true
        updatedFile.watermarkConfiguration = config
        updatedFile.modifiedDate = Date()
        
        fileManager.saveFile(updatedFile)
        
        let impact = UINotificationFeedbackGenerator()
        impact.notificationOccurred(.success)
    }
    
    private func deleteFile() {
        fileManager.deleteFile(file)
        
        let impact = UINotificationFeedbackGenerator()
        impact.notificationOccurred(.success)
        
        presentationMode.wrappedValue.dismiss()
    }
}

// MARK: - PDF View Wrapper
struct PDFViewWrapper: UIViewRepresentable {
    let document: PDFDocument
    @Binding var currentPage: Int
    
    func makeUIView(context: Context) -> PDFView {
        let pdfView = PDFView()
        pdfView.document = document
        pdfView.autoScales = true
        pdfView.displayMode = .singlePage
        pdfView.displayDirection = .horizontal
        pdfView.backgroundColor = UIColor.black
        
        return pdfView
    }
    
    func updateUIView(_ pdfView: PDFView, context: Context) {
        if pdfView.document != document {
            pdfView.document = document
        }
        
        // Update current page if needed
        if let page = document.page(at: currentPage), pdfView.currentPage != page {
            pdfView.go(to: page)
        }
    }
}

#Preview {
    FileViewerView(
        file: SavedFile(
            name: "Sample Document",
            type: .pdf,
            fileURL: URL(fileURLWithPath: "/tmp/sample.pdf"),
            fileSize: 1024000
        ),
        fileManager: FileManager_Custom()
    )
}
