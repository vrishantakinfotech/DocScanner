//
//  ESignSaveOptionsView.swift
//  Document Scanner
//
//  Created by Jigar on 30/08/25.
//

import SwiftUI
import PDFKit

struct ESignSaveOptionsView: View {
    
    @ObservedObject var eSignSession: ESignSession
    @ObservedObject var pdfESignGenerator: PDFESignGenerator
    @ObservedObject var fileManager: FileManager_Custom
    
    @State private var fileName = ""
    @State private var showingPDFGenerator = false
    @State private var generatedPDFURL: URL?
    @State private var showingShareSheet = false
    
    let onComplete: (SavedFile) -> Void
    @Environment(\.presentationMode) var presentationMode
    @StateObject private var themeManager = ThemeManager()
    
    var body: some View {
        NavigationView {
            ZStack {
                AssetColors.backgroundPrimary.ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Header
                    headerView
                    
                    // Options
                    optionsView
                    
                    // Save button
                    saveButtonView
                }
            }
            .navigationTitle("Save Signed PDF")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(
                leading: Button("Cancel") {
                    presentationMode.wrappedValue.dismiss()
                }
            )
            .themedNavigationBar()
        }
        .preferredColorScheme(themeManager.currentTheme.colorScheme)
        .sheet(isPresented: $showingPDFGenerator) {
            ESignPDFGeneratorView(
                eSignSession: eSignSession,
                pdfESignGenerator: pdfESignGenerator,
                fileName: fileName
            ) { pdfURL in
                generatedPDFURL = pdfURL
                showingPDFGenerator = false
                if let url = pdfURL {
                    savePDFToApp(pdfURL: url)
                }
            }
        }
        .sheet(isPresented: $showingShareSheet) {
            if let pdfURL = generatedPDFURL {
                ShareSheet(items: [pdfURL])
            }
        }
        .onAppear {
            setupFileName()
        }
    }
    
    // MARK: - Header View
    private var headerView: some View {
        VStack(spacing: 16) {
            // PDF info
            HStack {
                Image(systemName: "doc.text.fill")
                    .font(.system(size: 24))
                    .foregroundColor(Constants.Colors.primaryPurple)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("PDF Document")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(AssetColors.textPrimary)
                    
                    Text("\(eSignSession.totalPages) pages • \(eSignSession.signatures.count) signatures")
                        .font(.system(size: 14))
                        .foregroundColor(AssetColors.textSecondary)
                }
                
                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(AssetColors.backgroundSecondary)
            )
            .padding(.horizontal, 20)
        }
        .padding(.top, 20)
    }
    
    // MARK: - Options View
    private var optionsView: some View {
        VStack(spacing: 20) {
            // File name
            VStack(alignment: .leading, spacing: 8) {
                Text("File Name")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(AssetColors.textPrimary)
                
                TextField("Enter file name", text: $fileName)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .font(.system(size: 16))
            }
            .padding(.horizontal, 20)
            
            // Signature summary
            VStack(alignment: .leading, spacing: 12) {
                Text("Signatures Added")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(AssetColors.textPrimary)
                
                if eSignSession.signatures.isEmpty {
                    Text("No signatures added")
                        .font(.system(size: 14))
                        .foregroundColor(AssetColors.textSecondary)
                        .padding(.vertical, 8)
                } else {
                    ForEach(Array(eSignSession.signatures.enumerated()), id: \.element.id) { index, signature in
                        HStack {
                            Image(systemName: signature.signatureType.systemImage)
                                .font(.system(size: 16))
                                .foregroundColor(Constants.Colors.primaryPurple)
                                .frame(width: 20)
                            
                            VStack(alignment: .leading, spacing: 2) {
                                Text(signature.signatureType.displayName)
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(AssetColors.textPrimary)
                                
                                Text("Page \(signature.pageNumber)")
                                    .font(.system(size: 12))
                                    .foregroundColor(AssetColors.textSecondary)
                            }
                            
                            Spacer()
                            
                            Text(signature.position.displayName)
                                .font(.system(size: 12))
                                .foregroundColor(AssetColors.textSecondary)
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            .padding(.horizontal, 20)
            
            Spacer()
        }
    }
    
    // MARK: - Save Button View
    private var saveButtonView: some View {
        VStack(spacing: 16) {
            Button(action: {
                showingPDFGenerator = true
            }) {
                HStack(spacing: 12) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 18, weight: .medium))
                    Text("Save Signed PDF")
                        .font(.system(size: 16, weight: .semibold))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: 25)
                        .fill(Constants.Colors.primaryPurple)
                )
            }
            .disabled(fileName.isEmpty)
            
            Button(action: {
                if let pdfURL = generatedPDFURL {
                    showingShareSheet = true
                }
            }) {
                HStack(spacing: 12) {
                    Image(systemName: "square.and.arrow.up")
                        .font(.system(size: 18, weight: .medium))
                    Text("Share PDF")
                        .font(.system(size: 16, weight: .medium))
                }
                .foregroundColor(Constants.Colors.primaryPurple)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: 25)
                        .fill(Constants.Colors.primaryPurple.opacity(0.1))
                )
            }
            .disabled(generatedPDFURL == nil)
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 20)
    }
    
    // MARK: - Helper Methods
    private func setupFileName() {
        if let pdfURL = eSignSession.pdfURL {
            let originalName = pdfURL.deletingPathExtension().lastPathComponent
            fileName = "Signed_\(originalName)"
        } else {
            fileName = "Signed_Document"
        }
    }
    
    private func savePDFToApp(pdfURL: URL) {
        if let savedFile = fileManager.createFileFromPDF(
            url: pdfURL,
            name: fileName
        ) {
            fileManager.saveFile(savedFile)
            onComplete(savedFile)
            
            // Provide haptic feedback
            let impact = UINotificationFeedbackGenerator()
            impact.notificationOccurred(.success)
            
            print("✅ Signed PDF saved successfully: \(savedFile.displayName)")
        } else {
            print("❌ Failed to save signed PDF to app file system")
        }
    }
}

// MARK: - ESign PDF Generator View
struct ESignPDFGeneratorView: View {
    @ObservedObject var eSignSession: ESignSession
    @ObservedObject var pdfESignGenerator: PDFESignGenerator
    let fileName: String
    @Environment(\.presentationMode) var presentationMode
    @State private var showSuccess = false
    let onComplete: (URL?) -> Void
    
    var body: some View {
        NavigationView {
            VStack(spacing: 30) {
                Spacer()
                
                // Progress indicator or success message
                VStack(spacing: 20) {
                    if showSuccess {
                        // Success state
                        VStack(spacing: 20) {
                            ZStack {
                                Circle()
                                    .fill(Constants.Colors.accentGreen)
                                    .frame(width: 120, height: 120)
                                
                                Image(systemName: "checkmark")
                                    .font(.system(size: 48, weight: .bold))
                                    .foregroundColor(.white)
                            }
                            
                            Text("PDF Signed Successfully!")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white)
                            
                            Text("\(eSignSession.signatures.count) signatures added")
                                .font(.system(size: 14))
                                .foregroundColor(.gray)
                            
                            Text("Saving to app...")
                                .font(.system(size: 12))
                                .foregroundColor(.gray)
                                .padding(.top, 4)
                        }
                    } else {
                        // Progress state
                        ZStack {
                            Circle()
                                .stroke(Color.gray.opacity(0.3), lineWidth: 8)
                                .frame(width: 120, height: 120)
                            
                            Circle()
                                .trim(from: 0, to: pdfESignGenerator.processingProgress)
                                .stroke(Constants.Colors.primaryPurple, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                                .frame(width: 120, height: 120)
                                .rotationEffect(.degrees(-90))
                                .animation(.easeInOut(duration: 0.5), value: pdfESignGenerator.processingProgress)
                            
                            Text("\(Int(pdfESignGenerator.processingProgress * 100))%")
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(.white)
                        }
                        
                        Text("Adding Signatures...")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                        
                        Text("Processing \(eSignSession.signatures.count) signatures")
                            .font(.system(size: 14))
                            .foregroundColor(.gray)
                    }
                }
                
                Spacer()
                
                // Cancel button
                Button("Cancel") {
                    presentationMode.wrappedValue.dismiss()
                }
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.white)
                .padding(.horizontal, 30)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 25)
                        .fill(Color.white.opacity(0.1))
                )
            }
            .padding()
            .background(Color.black.ignoresSafeArea())
            .navigationBarHidden(true)
        }
        .preferredColorScheme(.dark)
        .onAppear {
            generateSignedPDF()
        }
    }
    
    private func generateSignedPDF() {
        guard let document = eSignSession.pdfDocument else {
            onComplete(nil)
            return
        }
        
        Task {
            let signedDocument = await pdfESignGenerator.addSignaturesToPDF(document, signatures: eSignSession.signatures)
            
            await MainActor.run {
                if let signedDoc = signedDocument {
                    // Save to app documents directory
                    let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
                    let fileURL = documentsPath.appendingPathComponent("\(fileName)_\(UUID().uuidString).pdf")
                    
                    if signedDoc.write(to: fileURL) {
                        // Show success state
                        withAnimation(.easeInOut(duration: 0.5)) {
                            showSuccess = true
                        }
                        
                        // Wait a moment then complete
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                            onComplete(fileURL)
                        }
                    } else {
                        onComplete(nil)
                    }
                } else {
                    onComplete(nil)
                }
            }
        }
    }
}

#Preview {
    ESignSaveOptionsView(
        eSignSession: ESignSession(),
        pdfESignGenerator: PDFESignGenerator(),
        fileManager: FileManager_Custom()
    ) { _ in
        // Complete action
    }
}
