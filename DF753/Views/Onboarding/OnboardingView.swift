//
//  OnboardingView.swift
//  DF753
//

import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var gameState: GameState
    @State private var currentPage = 0
    @State private var opacity: Double = 0
    @State private var scale: CGFloat = 0.8
    
    let pages = [
        OnboardingPage(
            icon: "sparkles",
            title: "Welcome to the Journey",
            description: "Embark on an adventure through a vibrant digital world filled with challenges"
        ),
        OnboardingPage(
            icon: "square.grid.3x3.fill",
            title: "Master the Puzzles",
            description: "Each stage presents unique interactive challenges to test your skills"
        ),
        OnboardingPage(
            icon: "star.fill",
            title: "Collect Fragments",
            description: "Earn glowing fragments as you progress through different stages and difficulties"
        ),
        OnboardingPage(
            icon: "flag.checkered",
            title: "Begin Your Quest",
            description: "Your pathway awaits. Are you ready to start the odyssey?"
        )
    ]
    
    var body: some View {
        ZStack {
            GradientBackground(colors: [
                Color("NightBlue"),
                Color("DeepWarmOrange").opacity(0.4),
                Color("NightBlue")
            ])
            
            VStack(spacing: 40) {
                Spacer()
                
                TabView(selection: $currentPage) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        OnboardingPageView(page: pages[index])
                            .tag(index)
                    }
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .always))
                .frame(height: 500)
                
                Spacer()
                
                VStack(spacing: 16) {
                    if currentPage == pages.count - 1 {
                        StyledButton(title: "Start Journey", action: {
                            withAnimation(.easeInOut(duration: 0.5)) {
                                gameState.completeOnboarding()
                                gameState.startSession()
                            }
                        })
                        .padding(.horizontal, 32)
                        .transition(.opacity)
                    } else {
                        HStack(spacing: 16) {
                            StyledButton(title: "Skip", action: {
                                withAnimation {
                                    gameState.completeOnboarding()
                                    gameState.startSession()
                                }
                            }, style: .secondary, width: 100)
                            
                            StyledButton(title: "Next", action: {
                                withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                                    currentPage += 1
                                }
                            })
                        }
                        .padding(.horizontal, 32)
                    }
                }
                .padding(.bottom, 40)
            }
        }
        .onAppear {
            withAnimation(.easeIn(duration: 0.8)) {
                opacity = 1
                scale = 1
            }
        }
    }
}

struct OnboardingPage {
    let icon: String
    let title: String
    let description: String
}

struct OnboardingPageView: View {
    let page: OnboardingPage
    @State private var iconScale: CGFloat = 0.5
    @State private var iconRotation: Double = 0
    @State private var textOpacity: Double = 0
    
    var body: some View {
        VStack(spacing: 32) {
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            gradient: Gradient(colors: [
                                Color("DeepWarmOrange").opacity(0.3),
                                Color.clear
                            ]),
                            center: .center,
                            startRadius: 20,
                            endRadius: 100
                        )
                    )
                    .frame(width: 180, height: 180)
                
                Image(systemName: page.icon)
                    .font(.system(size: 80))
                    .foregroundColor(Color("NeonYellow"))
                    .scaleEffect(iconScale)
                    .rotationEffect(.degrees(iconRotation))
            }
            .padding(.top, 40)
            
            VStack(spacing: 16) {
                Text(page.title)
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                
                Text(page.description)
                    .font(.system(size: 17, weight: .regular))
                    .foregroundColor(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .opacity(textOpacity)
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.6)) {
                iconScale = 1.0
            }
            
            withAnimation(.easeInOut(duration: 0.8).delay(0.2)) {
                textOpacity = 1.0
            }
            
            withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
                iconRotation = 5
            }
        }
    }
}

