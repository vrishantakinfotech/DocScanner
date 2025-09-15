//
//  OnboardingView.swift
//  Document Scanner
//
//  Created by Jigar on 30/08/25.
//

import SwiftUI

struct OnboardingView: View {
    @State private var currentPage = 0
    @State private var dragAmount = CGSize.zero
    
    let onboardingItems = OnboardingItem.sampleData
    
    var body: some View {
        ZStack {
            // Background with gradient
            LinearGradient(
                gradient: Gradient(colors: [
                    Constants.Colors.backgroundStart,
                    Constants.Colors.backgroundEnd
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            // Floating background elements for visual depth
            GeometryReader { geometry in
                Circle()
                    .fill(Constants.Colors.primaryPurple.opacity(0.1))
                    .frame(width: 200, height: 200)
                    .offset(x: -50, y: -100)
                    .blur(radius: 60)
                
                Circle()
                    .fill(Constants.Colors.accentBlue.opacity(0.08))
                    .frame(width: 300, height: 300)
                    .offset(x: geometry.size.width - 100, y: geometry.size.height - 200)
                    .blur(radius: 80)
                
                Circle()
                    .fill(Constants.Colors.accentPink.opacity(0.06))
                    .frame(width: 150, height: 150)
                    .offset(x: geometry.size.width * 0.7, y: 100)
                    .blur(radius: 40)
            }
            
            VStack(spacing: 0) {
                // Header with skip button
                HStack {
                    Spacer()
                    Button("Skip") {
                        completeOnboarding()
                    }
                    .font(Constants.Fonts.body)
                    .foregroundColor(Constants.Colors.textSecondary)
                    .padding(.horizontal, Constants.Spacing.large)
                    .padding(.vertical, Constants.Spacing.small)
                    .background(
                        Capsule()
                            .fill(Constants.Colors.glassBackground)
                            .background(
                                Capsule()
                                    .stroke(Constants.Colors.glassBorder, lineWidth: 1)
                            )
                    )
                    .backdrop(blur: Constants.Onboarding.glassBlurRadius)
                    .padding(.top, Constants.Spacing.medium)
                    .padding(.trailing, Constants.Spacing.large)
                }
                
                Spacer()
                
                // Main content
                TabView(selection: $currentPage) {
                    ForEach(0..<onboardingItems.count, id: \.self) { index in
                        ModernOnboardingPageView(item: onboardingItems[index])
                            .tag(index)
                    }
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                .animation(Constants.Animation.smooth, value: currentPage)
                
                Spacer()
                
                // Page indicator
                HStack(spacing: Constants.Spacing.small) {
                    ForEach(0..<onboardingItems.count, id: \.self) { index in
                        RoundedRectangle(cornerRadius: Constants.Onboarding.pageIndicatorHeight / 2)
                            .fill(index == currentPage ? Constants.Colors.primaryPurple : Constants.Colors.textTertiary.opacity(0.3))
                            .frame(
                                width: index == currentPage ? Constants.Onboarding.pageIndicatorWidth : Constants.Onboarding.pageIndicatorHeight,
                                height: Constants.Onboarding.pageIndicatorHeight
                            )
                            .animation(Constants.Animation.bouncy, value: currentPage)
                    }
                }
                
                // Action buttons
                HStack(spacing: Constants.Spacing.medium) {
                    if currentPage > 0 {
                        Button(action: previousPage) {
                            HStack(spacing: Constants.Spacing.small) {
                                Image(systemName: "chevron.left")
                                    .font(.system(size: 16, weight: .semibold))
                                Text("Previous")
                                    .font(Constants.Fonts.button)
                            }
                            .foregroundColor(Constants.Colors.primaryPurple)
                            .frame(maxWidth: .infinity)
                            .frame(height: Constants.Onboarding.buttonHeight)
                            .background(
                                RoundedRectangle(cornerRadius: Constants.Effects.buttonCornerRadius)
                                    .fill(Constants.Colors.glassBackground)
                                    .background(
                                        RoundedRectangle(cornerRadius: Constants.Effects.buttonCornerRadius)
                                            .stroke(Constants.Colors.primaryPurple.opacity(0.3), lineWidth: 1.5)
                                    )
                            )
                            .backdrop(blur: 10)
                        }
                        .transition(.asymmetric(
                            insertion: .scale.combined(with: .opacity),
                            removal: .scale.combined(with: .opacity)
                        ))
                    }
                    
                    Button(action: nextPageOrFinish) {
                        HStack(spacing: Constants.Spacing.small) {
                            Text(currentPage == onboardingItems.count - 1 ? "Get Started" : "Next")
                                .font(Constants.Fonts.button)
                            
                            if currentPage < onboardingItems.count - 1 {
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 16, weight: .semibold))
                            } else {
                                Image(systemName: "arrow.right")
                                    .font(.system(size: 16, weight: .semibold))
                            }
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: Constants.Onboarding.buttonHeight)
                        .background(
                            LinearGradient(
                                gradient: Gradient(colors: [
                                    Constants.Colors.primaryPurple,
                                    Constants.Colors.secondaryPurple
                                ]),
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(Constants.Effects.buttonCornerRadius)
                        .shadow(
                            color: Constants.Colors.shadowSecondary,
                            radius: Constants.Effects.cardShadowRadius / 2,
                            x: 0,
                            y: Constants.Effects.cardShadowY / 2
                        )
                    }
                    .scaleEffect(currentPage == onboardingItems.count - 1 ? 1.02 : 1.0)
                    .animation(Constants.Animation.bouncy, value: currentPage)
                }
                .padding(.horizontal, Constants.Spacing.large)
                .padding(.bottom, Constants.Spacing.extraLarge)
                .animation(Constants.Animation.smooth, value: currentPage)
            }
        }
    }
    
    private func nextPageOrFinish() {
        withAnimation(Constants.Animation.bouncy) {
            if currentPage < onboardingItems.count - 1 {
                currentPage += 1
            } else {
                completeOnboarding()
            }
        }
    }
    
    private func previousPage() {
        withAnimation(Constants.Animation.bouncy) {
            if currentPage > 0 {
                currentPage -= 1
            }
        }
    }
    
    private func completeOnboarding() {
        // Save onboarding completion status
        UserDefaults.standard.set(true, forKey: "hasCompletedOnboarding")
        // Post notification to update app state
        NotificationCenter.default.post(name: .onboardingCompleted, object: nil)
    }
}

struct ModernOnboardingPageView: View {
    let item: OnboardingItem
    @State private var isVisible = false
    
    var body: some View {
        VStack(spacing: Constants.Spacing.extraLarge) {
            // Icon card with glassmorphism effect
            ZStack {
                // Background card
                RoundedRectangle(cornerRadius: Constants.Effects.glassCornerRadius)
                    .fill(Constants.Colors.glassBackground)
                    .background(
                        RoundedRectangle(cornerRadius: Constants.Effects.glassCornerRadius)
                            .stroke(Constants.Colors.glassBorder, lineWidth: 1)
                    )
                    .frame(width: Constants.Onboarding.cardSize, height: Constants.Onboarding.cardSize)
                    .backdrop(blur: Constants.Onboarding.glassBlurRadius)
                    .shadow(
                        color: Constants.Colors.shadowPrimary,
                        radius: Constants.Effects.cardShadowRadius,
                        x: 0,
                        y: Constants.Effects.cardShadowY
                    )
                
                // Icon with gradient background
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [
                                    getAccentColor(),
                                    getAccentColor().opacity(0.7)
                                ]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: Constants.Onboarding.iconSize, height: Constants.Onboarding.iconSize)
                        .shadow(
                            color: getAccentColor().opacity(0.3),
                            radius: 20,
                            x: 0,
                            y: 10
                        )
                    
                    Image(systemName: item.systemImageName)
                        .font(.system(size: 48, weight: .light, design: .rounded))
                        .foregroundColor(.white)
                }
                .scaleEffect(isVisible ? 1.0 : 0.8)
                .animation(Constants.Animation.bouncy.delay(0.3), value: isVisible)
            }
            .scaleEffect(isVisible ? 1.0 : 0.9)
            .opacity(isVisible ? 1.0 : 0.0)
            .animation(Constants.Animation.gentle.delay(0.1), value: isVisible)
            
            // Text content
            VStack(spacing: Constants.Spacing.medium) {
                Text(item.title)
                    .font(Constants.Fonts.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(Constants.Colors.textPrimary)
                    .multilineTextAlignment(.center)
                    .scaleEffect(isVisible ? 1.0 : 0.95)
                    .opacity(isVisible ? 1.0 : 0.0)
                    .animation(Constants.Animation.smooth.delay(0.4), value: isVisible)
                
                Text(item.description)
                    .font(Constants.Fonts.body)
                    .foregroundColor(Constants.Colors.textSecondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .frame(maxWidth: Constants.Onboarding.maxContentWidth)
                    .scaleEffect(isVisible ? 1.0 : 0.95)
                    .opacity(isVisible ? 1.0 : 0.0)
                    .animation(Constants.Animation.smooth.delay(0.6), value: isVisible)
            }
            .padding(.horizontal, Constants.Spacing.large)
        }
        .padding(.vertical, Constants.Spacing.huge)
        .onAppear {
            isVisible = true
        }
        .onDisappear {
            isVisible = false
        }
    }
    
    private func getAccentColor() -> Color {
        switch item.backgroundColor {
        case "primaryBlue":
            return Constants.Colors.accentBlue
        case "secondaryBlue":
            return Constants.Colors.primaryPurple
        case "accentGreen":
            return Constants.Colors.accentPink
        default:
            return Constants.Colors.accentOrange
        }
    }
}

// Custom backdrop modifier for glassmorphism effect
extension View {
    func backdrop(blur radius: CGFloat) -> some View {
        self.background(
            Rectangle()
                .fill(.ultraThinMaterial)
                .blur(radius: radius / 3)
        )
    }
}

#Preview {
    OnboardingView()
}
