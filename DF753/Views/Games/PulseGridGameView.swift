//
//  PulseGridGameView.swift
//  DF753
//

import SwiftUI
import Combine

struct PulseGridGameView: View {
    @EnvironmentObject var gameState: GameState
    @Environment(\.presentationMode) var presentationMode
    
    let difficulty: Difficulty
    let level: Int
    
    @StateObject private var gameLogic = PulseGridGameLogic()
    @State private var showResults = false
    
    var body: some View {
        ZStack {
            GradientBackground(colors: [
                Color("NightBlue"),
                Color("DeepWarmOrange").opacity(0.2),
                Color("NightBlue")
            ])
            
            VStack(spacing: 20) {
                // Header
                HStack {
                    Button(action: {
                        presentationMode.wrappedValue.dismiss()
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 28))
                            .foregroundColor(Color("NeonYellow"))
                    }
                    
                    Spacer()
                    
                    VStack(spacing: 4) {
                        Text("Score: \(gameLogic.score)")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.white)
                        
                        Text("Time: \(gameLogic.timeRemaining)s")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(Color("NeonYellow"))
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 20)
                
                // Progress Bar
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.white.opacity(0.2))
                            .frame(height: 8)
                        
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color("NeonYellow"))
                            .frame(width: geometry.size.width * CGFloat(gameLogic.timeRemaining) / CGFloat(gameLogic.totalTime), height: 8)
                    }
                }
                .frame(height: 8)
                .padding(.horizontal, 24)
                
                // Game Grid
                if gameLogic.isPlaying {
                    VStack(spacing: 12) {
                        ForEach(0..<gameLogic.gridSize, id: \.self) { row in
                            HStack(spacing: 12) {
                                ForEach(0..<gameLogic.gridSize, id: \.self) { col in
                                    let index = row * gameLogic.gridSize + col
                                    PulseGridTile(
                                        isActive: gameLogic.activeTiles.contains(index),
                                        wasTapped: gameLogic.tappedTiles.contains(index),
                                        action: {
                                            gameLogic.tapTile(index)
                                        }
                                    )
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 24)
                } else {
                    Spacer()
                    
                    VStack(spacing: 20) {
                        Text("Pulse Grid Escape")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(.white)
                        
                        Text("Tap the glowing tiles before they fade!")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.white.opacity(0.8))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 32)
                        
                        StyledButton(title: "Start", action: {
                            gameLogic.startGame(difficulty: difficulty, level: level)
                        })
                        .padding(.horizontal, 32)
                    }
                    
                    Spacer()
                }
                
                Spacer()
            }
        }
        .navigationBarHidden(true)
        .sheet(isPresented: $showResults) {
            GameResultsView(
                score: gameLogic.score,
                fragments: calculateFragments(),
                onDismiss: {
                    gameState.completeLevel(
                        game: .pulseGrid,
                        difficulty: difficulty,
                        level: level,
                        score: gameLogic.score
                    )
                    presentationMode.wrappedValue.dismiss()
                }
            )
            .environmentObject(gameState)
        }
        .onChange(of: gameLogic.gameEnded) { ended in
            if ended {
                showResults = true
            }
        }
    }
    
    private func calculateFragments() -> Int {
        return 10 * difficulty.fragmentsMultiplier
    }
}

class PulseGridGameLogic: ObservableObject {
    @Published var score = 0
    @Published var timeRemaining = 30
    @Published var activeTiles: Set<Int> = []
    @Published var tappedTiles: Set<Int> = []
    @Published var isPlaying = false
    @Published var gameEnded = false
    @Published var gridSize = 3
    
    var totalTime = 30
    private var timer: Timer?
    private var pulseTimer: Timer?
    private var difficulty: Difficulty = .easy
    private var level = 1
    
    func startGame(difficulty: Difficulty, level: Int) {
        self.difficulty = difficulty
        self.level = level
        
        // Configure based on difficulty and level (scaled for 10 levels instead of 5)
        switch difficulty {
        case .easy:
            gridSize = 3
            totalTime = max(30, 40 - level)
        case .medium:
            gridSize = 4
            totalTime = max(25, 35 - level)
        case .hard:
            gridSize = 5
            totalTime = max(20, 30 - level)
        }
        
        timeRemaining = totalTime
        score = 0
        activeTiles.removeAll()
        tappedTiles.removeAll()
        isPlaying = true
        gameEnded = false
        
        startTimers()
        activateRandomTiles()
    }
    
    private func startTimers() {
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            
            if self.timeRemaining > 0 {
                self.timeRemaining -= 1
            } else {
                self.endGame()
            }
        }
        
        let pulseInterval: TimeInterval
        switch difficulty {
        case .easy:
            pulseInterval = 2.0
        case .medium:
            pulseInterval = 1.5
        case .hard:
            pulseInterval = 1.0
        }
        
        pulseTimer = Timer.scheduledTimer(withTimeInterval: pulseInterval, repeats: true) { [weak self] _ in
            self?.activateRandomTiles()
        }
    }
    
    private func activateRandomTiles() {
        activeTiles.removeAll()
        
        let numTiles: Int
        let maxTiles = gridSize * gridSize / 2
        switch difficulty {
        case .easy:
            numTiles = min(2 + level / 2, maxTiles)
        case .medium:
            numTiles = min(3 + level / 2, maxTiles)
        case .hard:
            numTiles = min(4 + level / 2, maxTiles)
        }
        
        let totalCells = gridSize * gridSize
        var indices = Set<Int>()
        
        while indices.count < numTiles && indices.count < totalCells {
            indices.insert(Int.random(in: 0..<totalCells))
        }
        
        activeTiles = indices
    }
    
    func tapTile(_ index: Int) {
        guard isPlaying && !gameEnded else { return }
        
        if activeTiles.contains(index) && !tappedTiles.contains(index) {
            tappedTiles.insert(index)
            score += 10
        } else if !tappedTiles.contains(index) {
            score = max(0, score - 5)
        }
    }
    
    private func endGame() {
        timer?.invalidate()
        pulseTimer?.invalidate()
        timer = nil
        pulseTimer = nil
        gameEnded = true
    }
}

struct PulseGridTile: View {
    let isActive: Bool
    let wasTapped: Bool
    let action: () -> Void
    
    @State private var scale: CGFloat = 1.0
    
    var body: some View {
        Button(action: action) {
            RoundedRectangle(cornerRadius: 12)
                .fill(backgroundColor)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(borderColor, lineWidth: 3)
                )
                .aspectRatio(1, contentMode: .fit)
                .scaleEffect(scale)
                .shadow(color: shadowColor, radius: isActive ? 10 : 0)
        }
        .onChange(of: isActive) { active in
            if active {
                withAnimation(.easeInOut(duration: 0.3)) {
                    scale = 1.1
                }
            } else {
                withAnimation(.easeInOut(duration: 0.3)) {
                    scale = 1.0
                }
            }
        }
    }
    
    private var backgroundColor: Color {
        if wasTapped {
            return Color.green.opacity(0.3)
        } else if isActive {
            return Color("DeepWarmOrange")
        } else {
            return Color("NightBlue").opacity(0.5)
        }
    }
    
    private var borderColor: Color {
        if wasTapped {
            return Color.green
        } else if isActive {
            return Color("NeonYellow")
        } else {
            return Color.white.opacity(0.3)
        }
    }
    
    private var shadowColor: Color {
        if isActive {
            return Color("NeonYellow")
        } else {
            return Color.clear
        }
    }
}

