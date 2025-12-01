//
//  MainMenuView.swift
//  DF753
//

import SwiftUI

struct MainMenuView: View {
    @EnvironmentObject var gameState: GameState
    @State private var selectedGame: MiniGame?
    @State private var showSettings = false
    @State private var animateTitle = false
    @State private var animateCards = false
    @State private var currentPhraseIndex = 0
    @State private var phraseOpacity: Double = 0
    
    let motivationalPhrases = [
        "Ready to challenge yourself?",
        "Every level is a new adventure",
        "Can you master all 90 levels?",
        "Your next victory awaits",
        "Push your limits today",
        "Collect fragments, unlock glory",
        "The pathway to greatness starts here",
        "Sharpen your mind, rise higher",
        "30 levels per game—are you ready?",
        "Small steps lead to big achievements"
    ]
    
    var body: some View {
        NavigationView {
            ZStack {
                GradientBackground(colors: [
                    Color("NightBlue"),
                    Color("DeepWarmOrange").opacity(0.2),
                    Color("NightBlue")
                ])
                
                ScrollView {
                    VStack(spacing: 30) {
                        // Header
                        HStack {
                            Spacer()
                            
                            FragmentDisplay(count: gameState.progress.totalFragments)
                            
                            Button(action: {
                                showSettings = true
                            }) {
                                Image(systemName: "gearshape.fill")
                                    .font(.system(size: 24))
                                    .foregroundColor(Color("NeonYellow"))
                                    .frame(width: 44, height: 44)
                                    .background(
                                        Circle()
                                            .fill(Color("NightBlue").opacity(0.7))
                                    )
                            }
                        }
                        .padding(.horizontal, 24)
                        .padding(.top, 20)
                        
                        // Motivational Phrase
                        Text(motivationalPhrases[currentPhraseIndex])
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(Color("NeonYellow"))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 32)
                            .frame(height: 60)
                            .opacity(phraseOpacity)
                            .animation(.easeInOut(duration: 0.8), value: phraseOpacity)
                        
                        // Game Cards
                        VStack(spacing: 20) {
                            ForEach(MiniGame.allCases, id: \.self) { game in
                                NavigationLink(
                                    destination: DifficultySelectionView(game: game)
                                        .environmentObject(gameState),
                                    tag: game,
                                    selection: $selectedGame
                                ) {
                                    EmptyView()
                                }
                                .hidden()
                                
                                GameCard(
                                    game: game,
                                    levelsCompleted: getLevelsCompleted(for: game),
                                    action: {
                                        selectedGame = game
                                    }
                                )
                            }
                        }
                        .padding(.horizontal, 24)
                        .opacity(animateCards ? 1.0 : 0.0)
                        .offset(y: animateCards ? 0 : 20)
                        
                        Spacer(minLength: 40)
                    }
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showSettings) {
                SettingsView()
                    .environmentObject(gameState)
            }
        }
        .navigationViewStyle(StackNavigationViewStyle())
        .onAppear {
            withAnimation(.easeInOut(duration: 0.8)) {
                animateTitle = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                withAnimation(.easeInOut(duration: 0.5)) {
                    animateCards = true
                }
            }
            startPhraseRotation()
        }
    }
    
    private func startPhraseRotation() {
        // Show first phrase
        withAnimation(.easeInOut(duration: 0.8)) {
            phraseOpacity = 1.0
        }
        
        // Start rotation timer
        Timer.scheduledTimer(withTimeInterval: 4.0, repeats: true) { _ in
            // Fade out
            withAnimation(.easeInOut(duration: 0.5)) {
                phraseOpacity = 0.0
            }
            
            // Change phrase after fade out
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                currentPhraseIndex = (currentPhraseIndex + 1) % motivationalPhrases.count
                
                // Fade in with new phrase
                withAnimation(.easeInOut(duration: 0.8)) {
                    phraseOpacity = 1.0
                }
            }
        }
    }
    
    private func getLevelsCompleted(for game: MiniGame) -> Int {
        var count = 0
        for difficulty in Difficulty.allCases {
            for level in 1...10 {
                if gameState.getLevelProgress(game: game, difficulty: difficulty, level: level).isCompleted {
                    count += 1
                }
            }
        }
        return count
    }
}

struct GameCard: View {
    let game: MiniGame
    let levelsCompleted: Int
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 16) {
                HStack(spacing: 16) {
                    Image(systemName: game.icon)
                        .font(.system(size: 40))
                        .foregroundColor(Color("NeonYellow"))
                        .frame(width: 70, height: 70)
                        .background(
                            Circle()
                                .fill(Color("DeepWarmOrange").opacity(0.3))
                        )
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text(game.rawValue)
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.white)
                            .lineLimit(2)
                            .fixedSize(horizontal: false, vertical: true)
                        
                        Text(game.description)
                            .font(.system(size: 14, weight: .regular))
                            .foregroundColor(.white.opacity(0.7))
                            .lineLimit(2)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    
                    Spacer()
                }
                
                HStack {
                    Label("\(levelsCompleted)/30", systemImage: "flag.fill")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Color("NeonYellow"))
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Color("NeonYellow"))
                }
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color("NightBlue").opacity(0.9),
                                Color("DeepWarmOrange").opacity(0.2)
                            ]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(Color("DeepWarmOrange").opacity(0.5), lineWidth: 2)
                    )
                    .shadow(color: Color.black.opacity(0.3), radius: 10, x: 0, y: 5)
            )
        }
    }
}

