//
//  ESignPDFView.swift
//  Document Scanner
//
//  Created by Jigar on 30/08/25.
//

import SwiftUI
import PDFKit
import UIKit

struct ESignPDFView: View {
    let pdfURL: URL
    
    @StateObject private var eSignSession = ESignSession()
    @StateObject private var signatureManager = SignatureManager()
    @StateObject private var fileManager = FileManager_Custom()
    @StateObject private var pdfESignGenerator = PDFESignGenerator()
    @StateObject private var themeManager = ThemeManager()
    
    @State private var showingSignatureEditor = false
    @State private var showingSignatureLibrary = false
    @State private var showingSaveOptions = false
    @State private var showingShareSheet = false
    @State private var showingSuccessAlert = false
    @State private var signedPDFURL: URL?
    @State private var savedFileName = ""
    
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        NavigationView {
            ZStack {
                AssetColors.backgroundPrimary.ignoresSafeArea()
                
                if eSignSession.isLoading {
                    // Loading view
                    loadingView
                } else if eSignSession.pdfDocument != nil {
                    // PDF Preview and Signing View
                    pdfSigningView
                } else {
                    // Error view
                    errorView
                }
            }
            .navigationTitle("eSign PDF")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(
                leading: Button("Cancel") {
                    presentationMode.wrappedValue.dismiss()
                },
                trailing: eSignSession.pdfDocument != nil ? Button("Done") {
                    if eSignSession.hasSignatures {
                        showingSaveOptions = true
                    }
                } : nil
            )
            .themedNavigationBar()
        }
        .preferredColorScheme(themeManager.currentTheme.colorScheme)
        .sheet(isPresented: $showingSignatureEditor) {
            SignatureEditorView(
                signatureManager: signatureManager,
                onSave: { signature in
                    showingSignatureEditor = false
                    // Add signature to current page
                    addSignatureToCurrentPage(signature)
                }
            )
        }
        .sheet(isPresented: $showingSignatureLibrary) {
            SignatureLibraryView(
                signatureManager: signatureManager,
                onSelect: { signature in
                    showingSignatureLibrary = false
                    // Add signature to current page
                    addSignatureToCurrentPage(signature)
                }
            )
        }
        .sheet(isPresented: $showingSaveOptions) {
            ESignSaveOptionsView(
                eSignSession: eSignSession,
                pdfESignGenerator: pdfESignGenerator,
                fileManager: fileManager
            ) { savedFile in
                showingSaveOptions = false
                savedFileName = savedFile.displayName
                showingSuccessAlert = true
            }
        }
        .sheet(isPresented: $showingShareSheet) {
            if let pdfURL = signedPDFURL {
                ShareSheet(items: [pdfURL])
            }
        }
        .alert("PDF Signed Successfully!", isPresented: $showingSuccessAlert) {
            Button("View in Files") {
                presentationMode.wrappedValue.dismiss()
            }
            Button("Share PDF") {
                if let pdfURL = signedPDFURL {
                    showingShareSheet = true
                }
            }
            Button("OK") { }
        } message: {
            Text("Your signed PDF '\(savedFileName)' has been saved to the app and is now available in your Files tab.")
        }
        .onAppear {
            eSignSession.loadPDF(from: pdfURL)
        }
    }
    
    // MARK: - Loading View
    private var loadingView: some View {
        VStack(spacing: 20) {
            Spacer()
            
            // Loading indicator
            ProgressView()
                .scaleEffect(1.5)
                .progressViewStyle(CircularProgressViewStyle(tint: Constants.Colors.primaryPurple))
            
            Text("Loading PDF...")
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(AssetColors.textPrimary)
            
            Spacer()
        }
    }
    
    // MARK: - Error View
    private var errorView: some View {
        VStack(spacing: 20) {
            Spacer()
            
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 48))
                .foregroundColor(Constants.Colors.accentRed)
            
            Text("Failed to Load PDF")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(AssetColors.textPrimary)
            
            Text("The PDF file could not be loaded. Please try again.")
                .font(.system(size: 16))
                .foregroundColor(AssetColors.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            Button("Retry") {
                eSignSession.loadPDF(from: pdfURL)
            }
            .font(.system(size: 16, weight: .semibold))
            .foregroundColor(.white)
            .padding(.horizontal, 24)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Constants.Colors.primaryPurple)
            )
            
            Spacer()
        }
    }
    
    // MARK: - PDF Signing View
    private var pdfSigningView: some View {
        VStack(spacing: 0) {
            // PDF Preview
            PDFPreviewView(
                document: eSignSession.pdfDocument!,
                currentPage: $eSignSession.currentPage,
                signatures: eSignSession.getSignaturesForPage(eSignSession.currentPage)
            )
            .frame(maxHeight: .infinity)
            
            // Controls
            signingControlsView
        }
    }
    
    // MARK: - Signing Controls
    private var signingControlsView: some View {
        VStack(spacing: 16) {
            // Page navigation
            if eSignSession.totalPages > 1 {
                HStack {
                    Button(action: {
                        if eSignSession.currentPage > 1 {
                            eSignSession.currentPage -= 1
                        }
                    }) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(eSignSession.currentPage > 1 ? AssetColors.textPrimary : AssetColors.textSecondary)
                    }
                    .disabled(eSignSession.currentPage <= 1)
                    
                    Spacer()
                    
                    Text("Page \(eSignSession.currentPage) of \(eSignSession.totalPages)")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(AssetColors.textPrimary)
                    
                    Spacer()
                    
                    Button(action: {
                        if eSignSession.currentPage < eSignSession.totalPages {
                            eSignSession.currentPage += 1
                        }
                    }) {
                        Image(systemName: "chevron.right")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(eSignSession.currentPage < eSignSession.totalPages ? AssetColors.textPrimary : AssetColors.textSecondary)
                    }
                    .disabled(eSignSession.currentPage >= eSignSession.totalPages)
                }
                .padding(.horizontal, 20)
            }
            
            // Signature buttons
            HStack(spacing: 20) {
                Button(action: {
                    showingSignatureEditor = true
                }) {
                    VStack(spacing: 8) {
                        ZStack {
                            Circle()
                                .fill(Constants.Colors.primaryPurple)
                                .frame(width: 56, height: 56)
                            
                            Image(systemName: "pencil.and.outline")
                                .font(.system(size: 24, weight: .medium))
                                .foregroundColor(.white)
                        }
                        
                        Text("Draw")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(AssetColors.textPrimary)
                    }
                }
                
                Button(action: {
                    showingSignatureLibrary = true
                }) {
                    VStack(spacing: 8) {
                        ZStack {
                            Circle()
                                .fill(Constants.Colors.accentBlue)
                                .frame(width: 56, height: 56)
                            
                            Image(systemName: "folder")
                                .font(.system(size: 24, weight: .medium))
                                .foregroundColor(.white)
                        }
                        
                        Text("Library")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(AssetColors.textPrimary)
                    }
                }
                
                Button(action: {
                    // Add typed signature
                    addTypedSignature()
                }) {
                    VStack(spacing: 8) {
                        ZStack {
                            Circle()
                                .fill(Constants.Colors.accentPink)
                                .frame(width: 56, height: 56)
                            
                            Image(systemName: "textformat")
                                .font(.system(size: 24, weight: .medium))
                                .foregroundColor(.white)
                        }
                        
                        Text("Type")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(AssetColors.textPrimary)
                    }
                }
                
                Button(action: {
                    // Clear signatures on current page
                    clearSignaturesOnCurrentPage()
                }) {
                    VStack(spacing: 8) {
                        ZStack {
                            Circle()
                                .fill(Constants.Colors.accentRed)
                                .frame(width: 56, height: 56)
                            
                            Image(systemName: "trash")
                                .font(.system(size: 24, weight: .medium))
                                .foregroundColor(.white)
                        }
                        
                        Text("Clear")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(AssetColors.textPrimary)
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 20)
        }
        .background(
            Rectangle()
                .fill(AssetColors.backgroundSecondary)
                .blur(radius: 20)
        )
    }
    
    // MARK: - Helper Methods
    private func addSignatureToCurrentPage(_ savedSignature: SavedSignature) {
        var config = SignatureConfiguration()
        config.signatureType = savedSignature.signatureType
        config.pageNumber = eSignSession.currentPage
        config.text = savedSignature.text
        config.imageData = savedSignature.imageData
        config.drawnPathData = savedSignature.drawnPathData
        config.color = savedSignature.color
        config.fontName = savedSignature.fontName
        config.fontSize = savedSignature.fontSize
        
        eSignSession.addSignature(config)
    }
    
    private func addTypedSignature() {
        var config = SignatureConfiguration()
        config.signatureType = .typed
        config.pageNumber = eSignSession.currentPage
        config.text = "Your Name"
        config.position = .bottomRight
        
        eSignSession.addSignature(config)
    }
    
    private func clearSignaturesOnCurrentPage() {
        eSignSession.signatures.removeAll { $0.pageNumber == eSignSession.currentPage }
    }
}

// MARK: - PDF Preview View
struct PDFPreviewView: UIViewRepresentable {
    let document: PDFDocument
    @Binding var currentPage: Int
    let signatures: [SignatureConfiguration]
    
    func makeUIView(context: Context) -> PDFView {
        let pdfView = PDFView()
        pdfView.document = document
        pdfView.autoScales = true
        pdfView.displayMode = .singlePage
        pdfView.displayDirection = .vertical
        pdfView.usePageViewController(true)
        
        // Add tap gesture for signature placement
        let tapGesture = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handleTap(_:)))
        pdfView.addGestureRecognizer(tapGesture)
        
        return pdfView
    }
    
    func updateUIView(_ pdfView: PDFView, context: Context) {
        if let page = document.page(at: currentPage - 1) {
            pdfView.go(to: page)
        }
        
        // Update signatures
        updateSignatures(in: pdfView)
    }
    
    private func updateSignatures(in pdfView: PDFView) {
        guard let page = document.page(at: currentPage - 1) else { return }
        
        // Remove existing signature annotations
        let annotations = page.annotations
        for annotation in annotations {
            if annotation.userName == "Signature" {
                page.removeAnnotation(annotation)
            }
        }
        
        // Add new signatures
        for signature in signatures {
            if let annotation = createSignatureAnnotation(from: signature, page: page) {
                page.addAnnotation(annotation)
            }
        }
    }
    
    private func createSignatureAnnotation(from config: SignatureConfiguration, page: PDFPage) -> PDFAnnotation? {
        let pageBounds = page.bounds(for: .mediaBox)
        let margin: CGFloat = 20
        
        // Calculate position
        let position: CGPoint
        switch config.position {
        case .bottomLeft:
            position = CGPoint(x: margin, y: margin)
        case .bottomRight:
            position = CGPoint(x: pageBounds.width - config.size.width - margin, y: margin)
        case .bottomCenter:
            position = CGPoint(x: (pageBounds.width - config.size.width) / 2, y: margin)
        case .topLeft:
            position = CGPoint(x: margin, y: pageBounds.height - config.size.height - margin)
        case .topRight:
            position = CGPoint(x: pageBounds.width - config.size.width - margin, y: pageBounds.height - config.size.height - margin)
        case .topCenter:
            position = CGPoint(x: (pageBounds.width - config.size.width) / 2, y: pageBounds.height - config.size.height - margin)
        case .center:
            position = CGPoint(x: (pageBounds.width - config.size.width) / 2, y: (pageBounds.height - config.size.height) / 2)
        case .custom:
            position = config.customPosition
        }
        
        let annotationBounds = CGRect(
            x: position.x,
            y: position.y,
            width: config.size.width,
            height: config.size.height
        )
        
        let annotation = PDFAnnotation(bounds: annotationBounds, forType: .stamp, withProperties: nil)
        annotation.userName = "Signature"
        annotation.contents = config.text.isEmpty ? "Digital Signature" : config.text
        
        return annotation
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject {
        let parent: PDFPreviewView
        
        init(_ parent: PDFPreviewView) {
            self.parent = parent
        }
        
        @objc func handleTap(_ gesture: UITapGestureRecognizer) {
            // Handle tap for signature placement
            // This could be used for custom positioning
        }
    }
}


#Preview {
    ESignPDFView(pdfURL: URL(fileURLWithPath: "/path/to/sample.pdf"))
}
