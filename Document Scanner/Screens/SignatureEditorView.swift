//
//  SignatureEditorView.swift
//  Document Scanner
//
//  Created by Jigar on 30/08/25.
//

import SwiftUI
import UIKit

struct SignatureEditorView: View {
    @ObservedObject var signatureManager: SignatureManager
    @State private var signatureType: SignatureType = .drawn
    @State private var drawnSignature = DrawnSignature()
    @State private var typedText = ""
    @State private var selectedFont = "Helvetica"
    @State private var fontSize: Double = 16
    @State private var textColor = Color.black
    @State private var signatureName = ""
    @State private var showingImagePicker = false
    @State private var selectedImage: UIImage?
    @State private var isDrawing = false
    
    let onSave: (SavedSignature) -> Void
    @Environment(\.presentationMode) var presentationMode
    @StateObject private var themeManager = ThemeManager()
    
    var body: some View {
        NavigationView {
            ZStack {
                AssetColors.backgroundPrimary.ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Signature type selector
                    signatureTypeSelector
                    
                    // Signature editor
                    signatureEditorView
                    
                    // Controls
                    signatureControlsView
                }
            }
            .navigationTitle("Create Signature")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(
                leading: Button("Cancel") {
                    presentationMode.wrappedValue.dismiss()
                },
                trailing: Button("Save") {
                    saveSignature()
                }
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(Constants.Colors.primaryPurple)
            )
            .themedNavigationBar()
        }
        .preferredColorScheme(themeManager.currentTheme.colorScheme)
        .sheet(isPresented: $showingImagePicker) {
            ImagePicker(selectedImage: $selectedImage)
        }
        .onAppear {
            print("🖊️ SignatureEditorView appeared, signatureType: \(signatureType)")
            print("🖊️ DrawnSignature strokes count: \(drawnSignature.strokes.count)")
        }
    }
    
    // MARK: - Signature Type Selector
    private var signatureTypeSelector: some View {
        HStack(spacing: 20) {
            ForEach(SignatureType.allCases, id: \.self) { type in
                Button(action: {
                    signatureType = type
                }) {
                    VStack(spacing: 8) {
                        ZStack {
                            Circle()
                                .fill(signatureType == type ? Constants.Colors.primaryPurple : AssetColors.backgroundSecondary)
                                .frame(width: 60, height: 60)
                            
                            Image(systemName: type.systemImage)
                                .font(.system(size: 24, weight: .medium))
                                .foregroundColor(signatureType == type ? .white : AssetColors.textPrimary)
                        }
                        
                        Text(type.displayName)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(signatureType == type ? Constants.Colors.primaryPurple : AssetColors.textSecondary)
                    }
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
    }
    
    // MARK: - Signature Editor
    private var signatureEditorView: some View {
        VStack(spacing: 20) {
            // Signature preview area
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(AssetColors.backgroundSecondary)
                    .frame(height: 200)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(AssetColors.textSecondary.opacity(0.3), lineWidth: 1)
                    )
                
                switch signatureType {
                case .drawn:
                    ZStack {
                        DrawnSignatureView(signature: $drawnSignature, isDrawing: $isDrawing)
                        
                        // Show hint when no signature is drawn
                        if !drawnSignature.hasContent {
                            VStack(spacing: 8) {
                                Image(systemName: "pencil.and.outline")
                                    .font(.system(size: 24))
                                    .foregroundColor(AssetColors.textSecondary)
                                
                                Text("Draw your signature here")
                                    .font(.system(size: 14))
                                    .foregroundColor(AssetColors.textSecondary)
                                
                                if isDrawing {
                                    Text("Drawing...")
                                        .font(.system(size: 12))
                                        .foregroundColor(Constants.Colors.primaryPurple)
                                }
                            }
                        }
                    }
                case .typed:
                    TypedSignatureView(
                        text: $typedText,
                        fontName: $selectedFont,
                        fontSize: $fontSize,
                        textColor: $textColor
                    )
                case .image:
                    ImageSignatureView(selectedImage: $selectedImage)
                }
            }
            .padding(.horizontal, 20)
            
            // Type-specific controls
            if signatureType == .typed {
                typedSignatureControls
            } else if signatureType == .image {
                imageSignatureControls
            }
        }
    }
    
    // MARK: - Typed Signature Controls
    private var typedSignatureControls: some View {
        VStack(spacing: 16) {
            // Text input
            VStack(alignment: .leading, spacing: 8) {
                Text("Signature Text")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(AssetColors.textPrimary)
                
                TextField("Enter your name", text: $typedText)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .font(.system(size: 16))
            }
            
            // Font selection
            HStack {
                Text("Font")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(AssetColors.textPrimary)
                
                Spacer()
                
                Picker("Font", selection: $selectedFont) {
                    Text("Helvetica").tag("Helvetica")
                    Text("Times New Roman").tag("Times New Roman")
                    Text("Courier").tag("Courier")
                    Text("Arial").tag("Arial")
                }
                .pickerStyle(MenuPickerStyle())
            }
            
            // Font size
            HStack {
                Text("Size")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(AssetColors.textPrimary)
                
                Spacer()
                
                Slider(value: $fontSize, in: 12...48, step: 2)
                    .frame(width: 150)
                
                Text("\(Int(fontSize))")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(AssetColors.textPrimary)
                    .frame(width: 30)
            }
            
            // Color selection
            HStack {
                Text("Color")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(AssetColors.textPrimary)
                
                Spacer()
                
                HStack(spacing: 12) {
                    ForEach([Color.black, Color.blue, Color.red, Color.green], id: \.self) { color in
                        Button(action: {
                            textColor = color
                        }) {
                            Circle()
                                .fill(color)
                                .frame(width: 30, height: 30)
                                .overlay(
                                    Circle()
                                        .stroke(textColor == color ? Constants.Colors.primaryPurple : Color.clear, lineWidth: 3)
                                )
                        }
                    }
                }
            }
        }
        .padding(.horizontal, 20)
    }
    
    // MARK: - Image Signature Controls
    private var imageSignatureControls: some View {
        VStack(spacing: 16) {
            Button(action: {
                showingImagePicker = true
            }) {
                HStack(spacing: 12) {
                    Image(systemName: "photo")
                        .font(.system(size: 18, weight: .medium))
                    Text("Select Image")
                        .font(.system(size: 16, weight: .medium))
                }
                .foregroundColor(Constants.Colors.primaryPurple)
                .padding(.horizontal, 24)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Constants.Colors.primaryPurple.opacity(0.1))
                )
            }
        }
        .padding(.horizontal, 20)
    }
    
    // MARK: - Signature Controls
    private var signatureControlsView: some View {
        VStack(spacing: 16) {
            // Signature name
            VStack(alignment: .leading, spacing: 8) {
                Text("Signature Name")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(AssetColors.textPrimary)
                
                TextField("My Signature", text: $signatureName)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .font(.system(size: 16))
            }
            .padding(.horizontal, 20)
            
            // Action buttons
            HStack(spacing: 20) {
                if signatureType == .drawn {
                    Button("Clear") {
                        drawnSignature.clear()
                    }
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(AssetColors.textSecondary)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(AssetColors.backgroundSecondary)
                    )
                }
                
                Spacer()
                
                Button("Save Signature") {
                    saveSignature()
                }
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white)
                .padding(.horizontal, 24)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Constants.Colors.primaryPurple)
                )
            }
            .padding(.horizontal, 20)
        }
        .padding(.bottom, 20)
    }
    
    // MARK: - Helper Methods
    private func saveSignature() {
        let name = signatureName.isEmpty ? "My Signature" : signatureName
        var savedSignature = SavedSignature(name: name, signatureType: signatureType)
        
        switch signatureType {
        case .drawn:
            savedSignature.drawnPathData = drawnSignature.getPathData()
        case .typed:
            savedSignature.text = typedText
            savedSignature.fontName = selectedFont
            savedSignature.fontSize = fontSize
            savedSignature.color = textColor.toHex()
        case .image:
            savedSignature.imageData = selectedImage?.jpegData(compressionQuality: 0.8)
        }
        
        signatureManager.saveSignature(savedSignature)
        onSave(savedSignature)
    }
}

// MARK: - Drawn Signature View
struct DrawnSignatureView: View {
    @Binding var signature: DrawnSignature
    @Binding var isDrawing: Bool
    
    var body: some View {
        ZStack {
            // White background
            Rectangle()
                .fill(Color.white)
                .cornerRadius(8)
            
            // Drawing canvas
            GeometryReader { geometry in
                ZStack {
                    // Draw all completed strokes
                    ForEach(Array(signature.strokes.enumerated()), id: \.offset) { index, stroke in
                        Path { path in
                            if stroke.points.count > 1 {
                                path.move(to: stroke.points[0])
                                for i in 1..<stroke.points.count {
                                    path.addLine(to: stroke.points[i])
                                }
                            }
                        }
                        .stroke(Color.black, lineWidth: 3)
                        .animation(.none, value: signature.strokes.count)
                    }
                    
                    // Draw current stroke being drawn
                    if let currentStroke = signature.currentStroke, currentStroke.points.count > 1 {
                        Path { path in
                            path.move(to: currentStroke.points[0])
                            for i in 1..<currentStroke.points.count {
                                path.addLine(to: currentStroke.points[i])
                            }
                        }
                        .stroke(Color.black, lineWidth: 3)
                        .animation(.none, value: currentStroke.points.count)
                    }
                }
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { value in
                            print("🖊️ Drawing point: \(value.location)")
                            isDrawing = true
                            signature.addPoint(value.location)
                        }
                        .onEnded { _ in
                            print("🖊️ Finished stroke with \(signature.currentStroke?.points.count ?? 0) points")
                            isDrawing = false
                            signature.finishStroke()
                        }
                )
                .simultaneousGesture(
                    TapGesture()
                        .onEnded { _ in
                            print("🖊️ Tap detected on canvas")
                        }
                )
            }
        }
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(AssetColors.textSecondary.opacity(0.3), lineWidth: 1)
        )
        .onAppear {
            print("🖊️ DrawnSignatureView appeared")
        }
    }
}

// MARK: - Typed Signature View
struct TypedSignatureView: View {
    @Binding var text: String
    @Binding var fontName: String
    @Binding var fontSize: Double
    @Binding var textColor: Color
    
    var body: some View {
        Text(text.isEmpty ? "Your Name" : text)
            .font(.custom(fontName, size: fontSize))
            .foregroundColor(textColor)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.white)
            .cornerRadius(8)
    }
}

// MARK: - Image Signature View
struct ImageSignatureView: View {
    @Binding var selectedImage: UIImage?
    
    var body: some View {
        if let image = selectedImage {
            Image(uiImage: image)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.white)
                .cornerRadius(8)
        } else {
            VStack(spacing: 12) {
                Image(systemName: "photo")
                    .font(.system(size: 48))
                    .foregroundColor(AssetColors.textSecondary)
                
                Text("No image selected")
                    .font(.system(size: 16))
                    .foregroundColor(AssetColors.textSecondary)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.white)
            .cornerRadius(8)
        }
    }
}

// MARK: - Drawn Signature Model
class DrawnSignature: ObservableObject {
    @Published var strokes: [Stroke] = []
    @Published var currentStroke: Stroke?
    
    func addPoint(_ point: CGPoint) {
        if currentStroke == nil {
            currentStroke = Stroke()
            print("🖊️ Started new stroke")
        }
        currentStroke?.points.append(point)
        print("🖊️ Added point: \(point), total points: \(currentStroke?.points.count ?? 0)")
        
        // Trigger UI update
        objectWillChange.send()
    }
    
    func finishStroke() {
        if let stroke = currentStroke, !stroke.points.isEmpty {
            strokes.append(stroke)
            print("🖊️ Finished stroke with \(stroke.points.count) points, total strokes: \(strokes.count)")
            currentStroke = nil
            
            // Trigger UI update
            objectWillChange.send()
        } else {
            print("🖊️ No stroke to finish")
        }
    }
    
    func clear() {
        strokes.removeAll()
        currentStroke = nil
        
        // Trigger UI update
        objectWillChange.send()
    }
    
    func draw(in context: GraphicsContext, size: CGSize) {
        // Draw all completed strokes
        for stroke in strokes {
            if stroke.points.count > 1 {
                var path = Path()
                path.move(to: stroke.points[0])
                
                for i in 1..<stroke.points.count {
                    path.addLine(to: stroke.points[i])
                }
                
                context.stroke(path, with: .color(.black), lineWidth: 3)
            }
        }
        
        // Draw current stroke being drawn
        if let currentStroke = currentStroke, currentStroke.points.count > 1 {
            var path = Path()
            path.move(to: currentStroke.points[0])
            
            for i in 1..<currentStroke.points.count {
                path.addLine(to: currentStroke.points[i])
            }
            
            context.stroke(path, with: .color(.black), lineWidth: 3)
        }
    }
    
    func getPathData() -> Data? {
        // Convert strokes to data for saving
        return try? JSONEncoder().encode(strokes)
    }
    
    var hasContent: Bool {
        return !strokes.isEmpty || (currentStroke != nil && !currentStroke!.points.isEmpty)
    }
}


// MARK: - Color Extension
extension Color {
    func toHex() -> String {
        let uiColor = UIColor(self)
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0
        
        uiColor.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        
        let rgb = Int(red * 255) << 16 | Int(green * 255) << 8 | Int(blue * 255) << 0
        return String(format: "#%06x", rgb)
    }
}

#Preview {
    SignatureEditorView(signatureManager: SignatureManager()) { _ in
        // Save action
    }
}
