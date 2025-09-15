//
//  FeatureButton.swift
//  Document Scanner
//
//  Created by Jigar on 30/08/25.
//

import SwiftUI

struct FeatureButton: View {
    let feature: FeatureItem
    @State private var isPressed = false
    
    var body: some View {
        Button(action: {
            handleFeatureTap()
        }) {
            VStack(spacing: Constants.Spacing.small) {
                // Icon container
                ZStack {
                    RoundedRectangle(cornerRadius: Constants.CornerRadius.medium)
                        .fill(feature.backgroundColor.opacity(0.1))
                        .frame(width: 48, height: 48)
                    
                    Image(systemName: feature.systemImageName)
                        .font(.system(size: 24, weight: .medium))
                        .foregroundColor(feature.backgroundColor)
                }
                
                // Title
                Text(feature.title)
                    .font(Constants.Fonts.caption)
                    .foregroundColor(Constants.Colors.textPrimary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
        }
        .buttonStyle(FeatureButtonStyle())
        .scaleEffect(isPressed ? 0.95 : 1.0)
        .animation(Constants.Animation.snappy, value: isPressed)
        .onLongPressGesture(minimumDuration: 0) { 
            // Handle press state
        } onPressingChanged: { pressing in
            isPressed = pressing
        }
    }
    
    private func handleFeatureTap() {
        // Add haptic feedback
        let impact = UIImpactFeedbackGenerator(style: .light)
        impact.impactOccurred()
        
        // Handle different feature actions
        switch feature.action {
        case .scanCode:
            NotificationCenter.default.post(name: .scanCodeTapped, object: nil)
        case .watermark:
            NotificationCenter.default.post(name: .watermarkTapped, object: nil)
        case .eSignPDF:
            NotificationCenter.default.post(name: .eSignTapped, object: nil)
        case .splitPDF:
            print("Split PDF tapped")
        case .mergePDF:
            print("Merge PDF tapped")
        case .protectPDF:
            print("Protect PDF tapped")
        case .compressPDF:
            print("Compress PDF tapped")
        case .allTools:
            print("All Tools tapped")
        }
    }
}

struct FeatureButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            .animation(Constants.Animation.fastDuration == 0.2 ? .easeInOut(duration: 0.1) : Constants.Animation.snappy, value: configuration.isPressed)
    }
}

// MARK: - Notification Extensions
extension Notification.Name {
    static let scanCodeTapped = Notification.Name("scanCodeTapped")
    static let watermarkTapped = Notification.Name("watermarkTapped")
    static let eSignTapped = Notification.Name("eSignTapped")
    static let switchToFilesTab = Notification.Name("switchToFilesTab")
}

#Preview {
    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: Constants.Spacing.medium), count: 4), spacing: Constants.Spacing.medium) {
        ForEach(FeatureItem.sampleFeatures.prefix(4)) { feature in
            FeatureButton(feature: feature)
        }
    }
    .padding()
    .background(Constants.Colors.backgroundStart)
}
