//
//  Document_ScannerApp.swift
//  Document Scanner
//
//  Created by Jigar on 30/08/25.
//

import SwiftUI

@main
struct Document_ScannerApp: App {
    let persistenceController = PersistenceController.shared
    @State private var hasCompletedOnboarding = UserDefaults.standard.bool(forKey: "hasCompletedOnboarding")

    var body: some Scene {
        WindowGroup {
            if hasCompletedOnboarding {
                ContentView()
                    .environment(\.managedObjectContext, persistenceController.container.viewContext)
            } else {
                OnboardingView()
                    .onReceive(NotificationCenter.default.publisher(for: .onboardingCompleted)) { _ in
                        hasCompletedOnboarding = true
                    }
            }
        }
    }
}

extension Notification.Name {
    static let onboardingCompleted = Notification.Name("onboardingCompleted")
}
