//
//  OnboardingItem.swift
//  Document Scanner
//
//  Created by Jigar on 30/08/25.
//

import Foundation

struct OnboardingItem: Identifiable, Hashable {
    let id = UUID()
    let title: String
    let description: String
    let systemImageName: String
    let backgroundColor: String
    
    static let sampleData: [OnboardingItem] = [
        OnboardingItem(
            title: "Scan Anything",
            description: "Transform any document into a crystal-clear digital copy with AI-powered scanning technology.",
            systemImageName: Constants.SystemImages.documentScan,
            backgroundColor: "primaryBlue"
        ),
        OnboardingItem(
            title: "Smart Enhancement",
            description: "Automatically crop, straighten, and enhance your scans with intelligent edge detection and filters.",
            systemImageName: Constants.SystemImages.camera,
            backgroundColor: "accentGreen"
        ),
        OnboardingItem(
            title: "Seamless Organization",
            description: "Keep your digital documents perfectly organized with smart folders and instant cloud synchronization.",
            systemImageName: Constants.SystemImages.folder,
            backgroundColor: "secondaryBlue"
        )
    ]
}
