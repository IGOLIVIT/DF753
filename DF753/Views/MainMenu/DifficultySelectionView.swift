//
//  DifficultySelectionView.swift
//  DF753
//

import SwiftUI

struct DifficultySelectionView: View {
    @EnvironmentObject var gameState: GameState
    @Environment(\.presentationMode) var presentationMode
    let game: MiniGame
    
    @State private var selectedDifficulty: Difficulty?
    @State private var animateCards = false
    
    var body: some View {
        ZStack {
            GradientBackground(colors: [
                Color("NightBlue"),
                Color("DeepWarmOrange").opacity(0.3),
                Color("NightBlue")
            ])
            
            VStack(spacing: 30) {
                // Header
                HStack {
                    Button(action: {
                        presentationMode.wrappedValue.dismiss()
                    }) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(Color("NeonYellow"))
                            .frame(width: 44, height: 44)
                    }
                    
                    Spacer()
                    
                    FragmentDisplay(count: gameState.progress.totalFragments)
                }
                .padding(.horizontal, 24)
                .padding(.top, 20)
                
                VStack(spacing: 12) {
                    Image(systemName: game.icon)
                        .font(.system(size: 60))
                        .foregroundColor(Color("NeonYellow"))
                    
                    Text(game.rawValue)
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                    
                    Text("Select Difficulty")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.white.opacity(0.7))
                }
                
                // Difficulty Cards
                VStack(spacing: 20) {
                    ForEach(Array(Difficulty.allCases.enumerated()), id: \.element) { index, difficulty in
                        NavigationLink(
                            destination: LevelSelectionView(game: game, difficulty: difficulty)
                                .environmentObject(gameState),
                            tag: difficulty,
                            selection: $selectedDifficulty
                        ) {
                            EmptyView()
                        }
                        .hidden()
                        
                        DifficultyCard(
                            difficulty: difficulty,
                            levelsCompleted: getLevelsCompleted(for: difficulty),
                            action: {
                                selectedDifficulty = difficulty
                            }
                        )
                        .offset(y: animateCards ? 0 : 50)
                        .opacity(animateCards ? 1.0 : 0.0)
                        .animation(
                            .spring(response: 0.6, dampingFraction: 0.7)
                                .delay(Double(index) * 0.1),
                            value: animateCards
                        )
                    }
                }
                .padding(.horizontal, 24)
                
                Spacer()
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            withAnimation {
                animateCards = true
            }
        }
    }
    
    private func getLevelsCompleted(for difficulty: Difficulty) -> Int {
        var count = 0
        for level in 1...10 {
            if gameState.getLevelProgress(game: game, difficulty: difficulty, level: level).isCompleted {
                count += 1
            }
        }
        return count
    }
}

struct DifficultyCard: View {
    let difficulty: Difficulty
    let levelsCompleted: Int
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 20) {
                VStack(spacing: 8) {
                    Image(systemName: iconName)
                        .font(.system(size: 32))
                        .foregroundColor(Color("NeonYellow"))
                    
                    Text(difficulty.rawValue)
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.white)
                }
                .frame(width: 100)
                
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: "flag.fill")
                            .foregroundColor(Color("NeonYellow"))
                        Text("\(levelsCompleted) / 10 Levels")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.white)
                    }
                    
                    HStack {
                        Image(systemName: "sparkles")
                            .foregroundColor(Color("NeonYellow"))
                        Text("\(difficulty.fragmentsMultiplier)x Fragments")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.white)
                    }
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(Color("NeonYellow"))
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: gradientColors),
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(borderColor, lineWidth: 2)
                    )
                    .shadow(color: Color.black.opacity(0.3), radius: 10, x: 0, y: 5)
            )
        }
    }
    
    private var iconName: String {
        switch difficulty {
        case .easy: return "star.fill"
        case .medium: return "star.leadinghalf.filled"
        case .hard: return "flame.fill"
        }
    }
    
    private var gradientColors: [Color] {
        switch difficulty {
        case .easy:
            return [Color("NightBlue").opacity(0.9), Color.green.opacity(0.2)]
        case .medium:
            return [Color("NightBlue").opacity(0.9), Color.orange.opacity(0.2)]
        case .hard:
            return [Color("NightBlue").opacity(0.9), Color.red.opacity(0.2)]
        }
    }
    
    private var borderColor: Color {
        switch difficulty {
        case .easy: return Color.green.opacity(0.5)
        case .medium: return Color.orange.opacity(0.5)
        case .hard: return Color.red.opacity(0.5)
        }
    }
}

