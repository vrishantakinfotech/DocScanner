//
//  PDFWatermarkView.swift
//  Document Scanner
//
//  Created by Jigar on 30/08/25.
//

import SwiftUI
import PDFKit
import UniformTypeIdentifiers

struct PDFWatermarkView: View {
    let pdfURL: URL
    @State private var pdfDocument: PDFDocument?
    @State private var currentPageIndex: Int = 0
    @State private var showingWatermarkEditor = false
    @State private var selectedWatermarkConfig: WatermarkConfiguration?
    @State private var watermarkedPDFURL: URL?
    @State private var showingShareSheet = false
    @State private var showingSaveAlert = false
    @State private var isProcessing = false
    @StateObject private var watermarkManager = WatermarkManager()
    @StateObject private var fileManager = FileManager_Custom()
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.black.ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // PDF Viewer
                    pdfViewerSection
                    
                    // Control buttons
                    controlButtonsSection
                }
                
                // Processing overlay
                if isProcessing {
                    processingOverlay
                }
            }
            .navigationTitle("PDF Preview")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(
                leading: ThemedNavigationBarItems.cancelButton {
                    // Stop accessing security-scoped resource
                    pdfURL.stopAccessingSecurityScopedResource()
                    presentationMode.wrappedValue.dismiss()
                },
                trailing: HStack {
                    if watermarkedPDFURL != nil {
                        ThemedNavigationBarItems.saveButton {
                            showingSaveAlert = true
                        }
                        
                        ThemedNavigationBarItems.iconButton(systemName: "square.and.arrow.up") {
                            showingShareSheet = true
                        }
                    }
                }
            )
            .themedNavigationBar()
        }
        .sheet(isPresented: $showingWatermarkEditor) {
            PDFWatermarkEditorView(
                pdfDocument: pdfDocument,
                currentPage: currentPageIndex,
                watermarkManager: watermarkManager
            ) { config in
                selectedWatermarkConfig = config
                applyWatermarkToPDF(config)
            }
        }
        .sheet(isPresented: $showingShareSheet) {
            if let url = watermarkedPDFURL {
                ShareSheet(items: [url])
            }
        }
        .alert("PDF Saved", isPresented: $showingSaveAlert) {
            Button("View in Files") {
                // Switch to Files tab
                NotificationCenter.default.post(name: .switchToFilesTab, object: nil)
                presentationMode.wrappedValue.dismiss()
            }
            Button("OK") { }
        } message: {
            Text("The watermarked PDF has been saved successfully.")
        }
        .onAppear {
            loadPDF()
        }
        .onDisappear {
            pdfURL.stopAccessingSecurityScopedResource()
        }
    }
    
    // MARK: - PDF Viewer Section
    private var pdfViewerSection: some View {
        GeometryReader { geometry in
            if let document = pdfDocument {
                PDFViewRepresentable(
                    document: document,
                    currentPage: $currentPageIndex
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                VStack(spacing: 16) {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .scaleEffect(1.2)
                    
                    Text("Loading PDF...")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.white)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
    }
    
    // MARK: - Control Buttons Section
    private var controlButtonsSection: some View {
        VStack(spacing: 16) {
            // Page navigation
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
            
            // Main action buttons
            HStack(spacing: 20) {
                // Watermark button
                Button(action: {
                    showingWatermarkEditor = true
                }) {
                    HStack(spacing: 12) {
                        Image(systemName: "photo.badge.plus")
                            .font(.system(size: 18, weight: .medium))
                        
                        Text(selectedWatermarkConfig != nil ? "Edit Watermark" : "Add Watermark")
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
                
                // Remove watermark button (if watermark exists)
                if selectedWatermarkConfig != nil {
                    Button(action: {
                        removeWatermark()
                    }) {
                        Image(systemName: "trash")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(.white)
                            .frame(width: 44, height: 44)
                            .background(
                                Circle()
                                    .fill(Color.red.opacity(0.8))
                            )
                    }
                }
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
    
    // MARK: - Processing Overlay
    private var processingOverlay: some View {
        ZStack {
            Color.black.opacity(0.6)
                .ignoresSafeArea()
            
            VStack(spacing: 16) {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    .scaleEffect(1.5)
                
                Text("Processing PDF...")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(.white)
                
                Text("Adding watermark to all pages")
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.8))
            }
            .padding(32)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.black.opacity(0.8))
            )
        }
    }
    
    // MARK: - Helper Methods
    private func loadPDF() {
        guard let document = PDFDocument(url: pdfURL) else {
            print("Failed to load PDF document")
            return
        }
        
        self.pdfDocument = document
        print("PDF loaded successfully with \(document.pageCount) pages")
    }
    
    private func applyWatermarkToPDF(_ config: WatermarkConfiguration) {
        guard let document = pdfDocument else { return }
        
        isProcessing = true
        
        DispatchQueue.global(qos: .userInitiated).async {
            let watermarkedDocument = self.createWatermarkedPDF(document: document, config: config)
            
            DispatchQueue.main.async {
                if let watermarkedDoc = watermarkedDocument {
                    // Save watermarked PDF to temporary location
                    let tempURL = self.saveWatermarkedPDF(watermarkedDoc)
                    self.watermarkedPDFURL = tempURL
                    self.pdfDocument = watermarkedDoc
                }
                
                self.isProcessing = false
                
                let impact = UINotificationFeedbackGenerator()
                impact.notificationOccurred(.success)
            }
        }
    }
    
    private func createWatermarkedPDF(document: PDFDocument, config: WatermarkConfiguration) -> PDFDocument? {
        let watermarkedDocument = PDFDocument()
        
        for pageIndex in 0..<document.pageCount {
            guard let page = document.page(at: pageIndex) else { continue }
            
            // Convert PDF page to image
            let pageRect = page.bounds(for: .mediaBox)
            let renderer = UIGraphicsImageRenderer(size: pageRect.size)
            
            let pageImage = renderer.image { context in
                // Fill with white background
                UIColor.white.setFill()
                context.fill(CGRect(origin: .zero, size: pageRect.size))
                
                // Draw the PDF page
                context.cgContext.translateBy(x: 0, y: pageRect.size.height)
                context.cgContext.scaleBy(x: 1, y: -1)
                page.draw(with: .mediaBox, to: context.cgContext)
            }
            
            // Apply watermark to the page image
            let watermarkedImage = watermarkManager.applyWatermark(to: pageImage, with: config)
            
            // Convert back to PDF page
            let watermarkedPage = PDFPage(image: watermarkedImage)
            watermarkedDocument.insert(watermarkedPage!, at: pageIndex)
        }
        
        return watermarkedDocument
    }
    
    private func saveWatermarkedPDF(_ document: PDFDocument) -> URL? {
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let originalName = pdfURL.deletingPathExtension().lastPathComponent
        let fileName = "Watermarked_\(originalName)_\(UUID().uuidString).pdf"
        let fileURL = documentsPath.appendingPathComponent(fileName)
        
        if document.write(to: fileURL) {
            // Save to file manager
            if let savedFile = fileManager.createFileFromPDF(
                url: fileURL,
                name: "Watermarked \(originalName)",
                watermarkConfig: selectedWatermarkConfig
            ) {
                fileManager.saveFile(savedFile)
            }
            
            return fileURL
        }
        
        return nil
    }
    
    private func removeWatermark() {
        selectedWatermarkConfig = nil
        watermarkedPDFURL = nil
        
        // Reload original PDF
        loadPDF()
        
        let impact = UIImpactFeedbackGenerator(style: .medium)
        impact.impactOccurred()
    }
}

// MARK: - PDF View Representable
struct PDFViewRepresentable: UIViewRepresentable {
    let document: PDFDocument
    @Binding var currentPage: Int
    
    func makeUIView(context: Context) -> PDFView {
        let pdfView = PDFView()
        pdfView.document = document
        pdfView.autoScales = true
        pdfView.displayMode = .singlePage
        pdfView.displayDirection = .horizontal
        pdfView.backgroundColor = UIColor.black
        
        // Set up notification for page changes
        NotificationCenter.default.addObserver(
            forName: .PDFViewPageChanged,
            object: pdfView,
            queue: .main
        ) { _ in
            if let currentPDFPage = pdfView.currentPage {
                let pageIndex = document.index(for: currentPDFPage)
                currentPage = pageIndex
            }
        }
        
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

// MARK: - Share Sheet
struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(activityItems: items, applicationActivities: nil)
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

#Preview {
    // Create a sample PDF URL for preview
    if let sampleURL = Bundle.main.url(forResource: "sample", withExtension: "pdf") {
        PDFWatermarkView(pdfURL: sampleURL)
    } else {
        Text("No sample PDF found")
    }
}
