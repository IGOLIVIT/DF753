//
//  LevelSelectionView.swift
//  DF753
//

import SwiftUI

struct LevelSelectionView: View {
    @EnvironmentObject var gameState: GameState
    @Environment(\.presentationMode) var presentationMode
    let game: MiniGame
    let difficulty: Difficulty
    
    @State private var selectedLevel: Int?
    @State private var animateLevels = false
    
    let columns = [
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible())
    ]
    
    var body: some View {
        ZStack {
            GradientBackground(colors: [
                Color("NightBlue"),
                Color("DeepWarmOrange").opacity(0.3),
                Color("NightBlue")
            ])
            
            ScrollView {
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
                        Text(difficulty.rawValue)
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(Color("NeonYellow"))
                        
                        Text("Select Level")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.white.opacity(0.7))
                    }
                    
                    // Level Grid
                    LazyVGrid(columns: columns, spacing: 20) {
                        ForEach(1...10, id: \.self) { level in
                            let progress = gameState.getLevelProgress(game: game, difficulty: difficulty, level: level)
                            let isLocked = level > 1 && !gameState.getLevelProgress(game: game, difficulty: difficulty, level: level - 1).isCompleted
                            
                            NavigationLink(
                                destination: getGameView(level: level),
                                tag: level,
                                selection: $selectedLevel
                            ) {
                                EmptyView()
                            }
                            .hidden()
                            
                            LevelCard(
                                level: level,
                                isCompleted: progress.isCompleted,
                                isLocked: isLocked,
                                action: {
                                    if !isLocked {
                                        selectedLevel = level
                                    }
                                }
                            )
                            .scaleEffect(animateLevels ? 1.0 : 0.5)
                            .opacity(animateLevels ? 1.0 : 0.0)
                            .animation(
                                .spring(response: 0.5, dampingFraction: 0.7)
                                    .delay(Double(level - 1) * 0.05),
                                value: animateLevels
                            )
                        }
                    }
                    .padding(.horizontal, 24)
                    
                    Spacer(minLength: 40)
                }
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            withAnimation {
                animateLevels = true
            }
        }
    }
    
    @ViewBuilder
    private func getGameView(level: Int) -> some View {
        switch game {
        case .pulseGrid:
            PulseGridGameView(difficulty: difficulty, level: level)
                .environmentObject(gameState)
        case .pathwayShift:
            PathwayShiftGameView(difficulty: difficulty, level: level)
                .environmentObject(gameState)
        case .echoSequence:
            EchoSequenceGameView(difficulty: difficulty, level: level)
                .environmentObject(gameState)
        }
    }
}

