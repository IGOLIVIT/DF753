//
//  SettingsView.swift
//  DF753
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var gameState: GameState
    @Environment(\.presentationMode) var presentationMode
    @State private var showResetAlert = false
    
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
                            Text("Settings")
                                .font(.system(size: 32, weight: .bold))
                                .foregroundColor(.white)
                            
                            Spacer()
                            
                            Button(action: {
                                presentationMode.wrappedValue.dismiss()
                            }) {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.system(size: 28))
                                    .foregroundColor(Color("NeonYellow"))
                            }
                        }
                        .padding(.horizontal, 24)
                        .padding(.top, 20)
                        
                        // Statistics Section
                        VStack(alignment: .leading, spacing: 20) {
                            Text("Statistics")
                                .font(.system(size: 22, weight: .bold))
                                .foregroundColor(Color("NeonYellow"))
                                .padding(.horizontal, 24)
                            
                            VStack(spacing: 16) {
                                StatisticRow(
                                    icon: "clock.fill",
                                    title: "Total Play Time",
                                    value: gameState.formattedPlayTime()
                                )
                                
                                StatisticRow(
                                    icon: "flag.checkered.fill",
                                    title: "Levels Completed",
                                    value: "\(gameState.progress.levelsCompleted)"
                                )
                                
                                StatisticRow(
                                    icon: "gamecontroller.fill",
                                    title: "Games Played",
                                    value: "\(gameState.progress.gamesPlayed)"
                                )
                                
                                StatisticRow(
                                    icon: "sparkles",
                                    title: "Total Fragments",
                                    value: "\(gameState.progress.totalFragments)"
                                )
                            }
                            .padding(.horizontal, 24)
                        }
                        
                        // Best Scores Section
                        VStack(alignment: .leading, spacing: 20) {
                            Text("Best Scores")
                                .font(.system(size: 22, weight: .bold))
                                .foregroundColor(Color("NeonYellow"))
                                .padding(.horizontal, 24)
                            
                            VStack(spacing: 12) {
                                ForEach(MiniGame.allCases, id: \.self) { game in
                                    BestScoreCard(game: game, gameState: gameState)
                                }
                            }
                            .padding(.horizontal, 24)
                        }
                        
                        // Reset Progress Button
                        VStack(spacing: 16) {
                            Text("Danger Zone")
                                .font(.system(size: 22, weight: .bold))
                                .foregroundColor(.red)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.horizontal, 24)
                            
                            Button(action: {
                                showResetAlert = true
                            }) {
                                HStack {
                                    Image(systemName: "exclamationmark.triangle.fill")
                                        .font(.system(size: 18))
                                    
                                    Text("Reset All Progress")
                                        .font(.system(size: 18, weight: .semibold))
                                }
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 50)
                                .background(Color.red)
                                .cornerRadius(15)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 15)
                                        .stroke(Color.white.opacity(0.3), lineWidth: 2)
                                )
                            }
                            .padding(.horizontal, 24)
                        }
                        
                        Spacer(minLength: 40)
                    }
                }
            }
            .navigationBarHidden(true)
            .alert(isPresented: $showResetAlert) {
                Alert(
                    title: Text("Reset All Progress"),
                    message: Text("Are you sure you want to reset all your progress? This action cannot be undone."),
                    primaryButton: .destructive(Text("Reset")) {
                        gameState.resetAllProgress()
                    },
                    secondaryButton: .cancel()
                )
            }
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
}

struct StatisticRow: View {
    let icon: String
    let title: String
    let value: String
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(Color("NeonYellow"))
                .frame(width: 40)
            
            Text(title)
                .font(.system(size: 17, weight: .medium))
                .foregroundColor(.white)
            
            Spacer()
            
            Text(value)
                .font(.system(size: 17, weight: .bold))
                .foregroundColor(Color("DeepWarmOrange"))
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color("NightBlue").opacity(0.5))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color("DeepWarmOrange").opacity(0.3), lineWidth: 1)
                )
        )
    }
}

struct BestScoreCard: View {
    let game: MiniGame
    let gameState: GameState
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: game.icon)
                    .font(.system(size: 20))
                    .foregroundColor(Color("NeonYellow"))
                
                Text(game.rawValue)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .lineLimit(1)
            }
            
            HStack(spacing: 16) {
                ForEach(Difficulty.allCases, id: \.self) { difficulty in
                    VStack(spacing: 4) {
                        Text(difficulty.rawValue)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.white.opacity(0.7))
                        
                        Text("\(getBestScore(difficulty: difficulty))")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(Color("DeepWarmOrange"))
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color("NightBlue").opacity(0.5))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color("DeepWarmOrange").opacity(0.3), lineWidth: 1)
                )
        )
    }
    
    private func getBestScore(difficulty: Difficulty) -> Int {
        var maxScore = 0
        for level in 1...10 {
            let score = gameState.getLevelProgress(game: game, difficulty: difficulty, level: level).bestScore
            maxScore = max(maxScore, score)
        }
        return maxScore
    }
}

