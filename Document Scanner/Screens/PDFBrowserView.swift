//
//  PDFBrowserView.swift
//  Document Scanner
//
//  Created by Jigar on 30/08/25.
//

import SwiftUI
import UniformTypeIdentifiers
import PDFKit

struct PDFBrowserView: View {
    @State private var showingDocumentPicker = false
    @State private var selectedPDFURL: URL?
    @State private var showingPDFViewer = false
    @State private var recentPDFs: [PDFDocument] = []
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        NavigationView {
            ZStack {
                Constants.Colors.backgroundStart.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Header section
                        headerSection
                        
                        // Browse PDF button
                        browsePDFSection
                        
                        // Recent PDFs section
                        if !recentPDFs.isEmpty {
                            recentPDFsSection
                        }
                        
                        // Instructions section
                        instructionsSection
                    }
                    .padding(.horizontal, Constants.Spacing.medium)
                    .padding(.bottom, 100)
                }
            }
            .navigationTitle("PDF Watermark")
            .navigationBarTitleDisplayMode(.large)
            .navigationBarItems(
                leading: ThemedNavigationBarItems.cancelButton {
                    presentationMode.wrappedValue.dismiss()
                }
            )
            .themedNavigationBar()
        }
        .sheet(isPresented: $showingDocumentPicker) {
            DocumentPicker(selectedURL: $selectedPDFURL)
        }
        .fullScreenCover(isPresented: $showingPDFViewer) {
            if let url = selectedPDFURL {
                PDFWatermarkView(pdfURL: url)
            }
        }
        .onChange(of: selectedPDFURL) { url in
            if url != nil {
                showingPDFViewer = true
            }
        }
        .onAppear {
            loadRecentPDFs()
        }
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        VStack(spacing: 16) {
            Image(systemName: "doc.text.fill.badge.plus")
                .font(.system(size: 48, weight: .medium))
                .foregroundColor(Constants.Colors.primaryPurple)
            
            VStack(spacing: 8) {
                Text("Add Watermark to PDF")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(Constants.Colors.textPrimary)
                
                Text("Select a PDF document to add watermarks")
                    .font(.system(size: 16))
                    .foregroundColor(Constants.Colors.textSecondary)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(.top, Constants.Spacing.large)
    }
    
    // MARK: - Browse PDF Section
    private var browsePDFSection: some View {
        VStack(spacing: 16) {
            Button(action: {
                showingDocumentPicker = true
            }) {
                VStack(spacing: 16) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Constants.Colors.primaryPurple.opacity(0.1))
                            .frame(height: 120)
                        
                        VStack(spacing: 12) {
                            Image(systemName: "folder.badge.plus")
                                .font(.system(size: 40, weight: .medium))
                                .foregroundColor(Constants.Colors.primaryPurple)
                            
                            Text("Browse PDF Files")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(Constants.Colors.primaryPurple)
                        }
                    }
                }
            }
            .buttonStyle(PlainButtonStyle())
            
            // Quick access buttons
            HStack(spacing: 12) {
                QuickAccessButton(
                    title: "Files App",
                    icon: "folder",
                    color: Constants.Colors.accentBlue
                ) {
                    showingDocumentPicker = true
                }
                
                QuickAccessButton(
                    title: "iCloud Drive",
                    icon: "icloud",
                    color: Constants.Colors.accentOrange
                ) {
                    showingDocumentPicker = true
                }
                
                QuickAccessButton(
                    title: "Documents",
                    icon: "doc.text",
                    color: Constants.Colors.accentPink
                ) {
                    showingDocumentPicker = true
                }
            }
        }
    }
    
    // MARK: - Recent PDFs Section
    private var recentPDFsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Recent PDFs")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(Constants.Colors.textPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 2), spacing: 12) {
                ForEach(0..<min(recentPDFs.count, 4), id: \.self) { index in
                    RecentPDFCard(pdf: recentPDFs[index]) {
                        // Handle recent PDF selection
                        // For now, just show document picker
                        showingDocumentPicker = true
                    }
                }
            }
        }
    }
    
    // MARK: - Instructions Section
    private var instructionsSection: some View {
        VStack(spacing: 16) {
            Text("How it works")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(Constants.Colors.textPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            VStack(spacing: 12) {
                InstructionStep(
                    number: 1,
                    title: "Select PDF",
                    description: "Browse and choose your PDF document"
                )
                
                InstructionStep(
                    number: 2,
                    title: "Preview PDF",
                    description: "View your document before adding watermark"
                )
                
                InstructionStep(
                    number: 3,
                    title: "Add Watermark",
                    description: "Choose from templates or create custom watermark"
                )
                
                InstructionStep(
                    number: 4,
                    title: "Save & Share",
                    description: "Save the watermarked PDF or share it directly"
                )
            }
        }
    }
    
    // MARK: - Helper Methods
    private func loadRecentPDFs() {
        // Load recent PDFs from UserDefaults or Core Data
        // For now, we'll use empty array
        recentPDFs = []
    }
}

// MARK: - Supporting Views

struct DocumentPicker: UIViewControllerRepresentable {
    @Binding var selectedURL: URL?
    @Environment(\.presentationMode) var presentationMode
    
    func makeUIViewController(context: Context) -> UIDocumentPickerViewController {
        let picker = UIDocumentPickerViewController(forOpeningContentTypes: [UTType.pdf])
        picker.delegate = context.coordinator
        picker.allowsMultipleSelection = false
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIDocumentPickerViewController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UIDocumentPickerDelegate {
        let parent: DocumentPicker
        
        init(_ parent: DocumentPicker) {
            self.parent = parent
        }
        
        func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
            guard let url = urls.first else { return }
            
            // Start accessing the security-scoped resource
            if url.startAccessingSecurityScopedResource() {
                parent.selectedURL = url
            }
            
            parent.presentationMode.wrappedValue.dismiss()
        }
        
        func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
            parent.presentationMode.wrappedValue.dismiss()
        }
    }
}

struct QuickAccessButton: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 24, weight: .medium))
                    .foregroundColor(color)
                    .frame(height: 30)
                
                Text(title)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(Constants.Colors.textPrimary)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(color.opacity(0.1))
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct RecentPDFCard: View {
    let pdf: PDFDocument
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 12) {
                // PDF thumbnail
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.gray.opacity(0.1))
                        .frame(height: 100)
                    
                    Image(systemName: "doc.text.fill")
                        .font(.system(size: 32, weight: .medium))
                        .foregroundColor(Constants.Colors.primaryPurple)
                }
                
                VStack(spacing: 4) {
                    Text("Document.pdf")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Constants.Colors.textPrimary)
                        .lineLimit(1)
                    
                    Text("2 pages")
                        .font(.system(size: 12))
                        .foregroundColor(Constants.Colors.textSecondary)
                }
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.white)
                    .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct InstructionStep: View {
    let number: Int
    let title: String
    let description: String
    
    var body: some View {
        HStack(spacing: 16) {
            // Step number
            ZStack {
                Circle()
                    .fill(Constants.Colors.primaryPurple)
                    .frame(width: 32, height: 32)
                
                Text("\(number)")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
            }
            
            // Step content
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(Constants.Colors.textPrimary)
                
                Text(description)
                    .font(.system(size: 14))
                    .foregroundColor(Constants.Colors.textSecondary)
            }
            
            Spacer()
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white.opacity(0.5))
        )
    }
}

#Preview {
    PDFBrowserView()
}
