//
//  ESignPDFBrowserView.swift
//  Document Scanner
//
//  Created by Jigar on 30/08/25.
//

import SwiftUI
import UniformTypeIdentifiers
import PDFKit

struct ESignPDFBrowserView: View {
    @State private var showingDocumentPicker = false
    @State private var selectedPDFURL: URL?
    @State private var showingESignView = false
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
            .navigationTitle("eSign PDF")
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
        .fullScreenCover(isPresented: $showingESignView) {
            if let url = selectedPDFURL {
                ESignPDFView(pdfURL: url)
            }
        }
        .onChange(of: selectedPDFURL) { url in
            if url != nil {
                showingESignView = true
            }
        }
        .onAppear {
            loadRecentPDFs()
        }
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        VStack(spacing: 16) {
            Text("Add Signature to PDF")
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(Constants.Colors.textPrimary)
                .multilineTextAlignment(.center)
            
            Text("Select a PDF document to add digital signatures")
                .font(.system(size: 16))
                .foregroundColor(Constants.Colors.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 20)
        }
    }
    
    // MARK: - Browse PDF Section
    private var browsePDFSection: some View {
        VStack(spacing: 20) {
            // Main browse button
            Button(action: {
                showingDocumentPicker = true
            }) {
                VStack(spacing: 16) {
                    ZStack {
                        Circle()
                            .fill(Constants.Colors.primaryPurple.opacity(0.1))
                            .frame(width: 80, height: 80)
                        
                        Image(systemName: "folder.badge.plus")
                            .font(.system(size: 32, weight: .medium))
                            .foregroundColor(Constants.Colors.primaryPurple)
                    }
                    
                    Text("Browse PDF Files")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Constants.Colors.primaryPurple)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 24)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Constants.Colors.backgroundSecondary)
                )
            }
            .buttonStyle(PlainButtonStyle())
            
            // Alternative sources
            HStack(spacing: 12) {
                Button(action: {
                    showingDocumentPicker = true
                }) {
                    HStack(spacing: 8) {
                        Image(systemName: "folder")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(Constants.Colors.accentBlue)
                        Text("Files App")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Constants.Colors.textPrimary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Constants.Colors.backgroundSecondary)
                    )
                }
                .buttonStyle(PlainButtonStyle())
                
                Button(action: {
                    showingDocumentPicker = true
                }) {
                    HStack(spacing: 8) {
                        Image(systemName: "icloud")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(Constants.Colors.accentOrange)
                        Text("iCloud Drive")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Constants.Colors.textPrimary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Constants.Colors.backgroundSecondary)
                    )
                }
                .buttonStyle(PlainButtonStyle())
                
                Button(action: {
                    showingDocumentPicker = true
                }) {
                    HStack(spacing: 8) {
                        Image(systemName: "doc.text")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(Constants.Colors.accentPink)
                        Text("Documents")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Constants.Colors.textPrimary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Constants.Colors.backgroundSecondary)
                    )
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
    }
    
    // MARK: - Recent PDFs Section
    private var recentPDFsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Recent PDFs")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(Constants.Colors.textPrimary)
            
            LazyVStack(spacing: 12) {
                ForEach(Array(recentPDFs.enumerated()), id: \.offset) { index, pdf in
                    Button(action: {
                        // For now, we can't get the URL from PDFDocument
                        // This would need to be enhanced to store URLs with PDFs
                    }) {
                        HStack(spacing: 16) {
                            Image(systemName: "doc.text.fill")
                                .font(.system(size: 24))
                                .foregroundColor(Constants.Colors.primaryPurple)
                                .frame(width: 40, height: 40)
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text("PDF Document \(index + 1)")
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(Constants.Colors.textPrimary)
                                
                                Text("\(pdf.pageCount) pages")
                                    .font(.system(size: 14))
                                    .foregroundColor(Constants.Colors.textSecondary)
                            }
                            
                            Spacer()
                            
                            Image(systemName: "chevron.right")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(Constants.Colors.textSecondary)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Constants.Colors.backgroundSecondary)
                        )
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
        }
    }
    
    // MARK: - Instructions Section
    private var instructionsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("How it works")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(Constants.Colors.textPrimary)
            
            VStack(spacing: 12) {
                instructionStepView(
                    number: 1,
                    title: "Select PDF",
                    description: "Browse and choose your PDF document"
                )
                
                instructionStepView(
                    number: 2,
                    title: "Preview PDF",
                    description: "View your document before adding signatures"
                )
                
                instructionStepView(
                    number: 3,
                    title: "Add Signature",
                    description: "Draw, type, or upload your digital signature"
                )
                
                instructionStepView(
                    number: 4,
                    title: "Save & Share",
                    description: "Save the signed PDF or share it directly"
                )
            }
        }
    }
    
    // MARK: - Instruction Step View
    private func instructionStepView(number: Int, title: String, description: String) -> some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(Constants.Colors.primaryPurple)
                    .frame(width: 32, height: 32)
                
                Text("\(number)")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(Constants.Colors.textPrimary)
                
                Text(description)
                    .font(.system(size: 14))
                    .foregroundColor(Constants.Colors.textSecondary)
            }
            
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Constants.Colors.backgroundSecondary)
        )
    }
    
    // MARK: - Helper Methods
    private func loadRecentPDFs() {
        // This would load recent PDFs from the file system
        // For now, we'll leave it empty
        recentPDFs = []
    }
}

#Preview {
    ESignPDFBrowserView()
}
