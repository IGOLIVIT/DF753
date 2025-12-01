//
//  EchoSequenceGameView.swift
//  DF753
//

import SwiftUI
import Combine

struct EchoSequenceGameView: View {
    @EnvironmentObject var gameState: GameState
    @Environment(\.presentationMode) var presentationMode
    
    let difficulty: Difficulty
    let level: Int
    
    @StateObject private var gameLogic = EchoSequenceGameLogic()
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
                        
                        Text("Round: \(gameLogic.currentRound)/\(gameLogic.totalRounds)")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(Color("NeonYellow"))
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 20)
                
                // Game Status
                Text(gameLogic.statusMessage)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(Color("NeonYellow"))
                    .padding(.horizontal, 24)
                    .frame(height: 30)
                
                // Game Area
                if gameLogic.isPlaying {
                    Spacer()
                    
                    // Symbol Grid
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 20) {
                        ForEach(gameLogic.symbols, id: \.self) { symbol in
                            EchoSymbolButton(
                                symbol: symbol,
                                isHighlighted: gameLogic.highlightedSymbol == symbol,
                                isEnabled: gameLogic.isInputMode,
                                action: {
                                    gameLogic.symbolTapped(symbol)
                                }
                            )
                        }
                    }
                    .padding(.horizontal, 24)
                    
                    Spacer()
                    
                    // Player Input Display
                    if gameLogic.isInputMode {
                        VStack(spacing: 12) {
                            Text("Your Input:")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.white.opacity(0.7))
                            
                            HStack(spacing: 8) {
                                ForEach(0..<gameLogic.playerSequence.count, id: \.self) { index in
                                    Text(gameLogic.playerSequence[index].icon)
                                        .font(.system(size: 24))
                                        .frame(width: 40, height: 40)
                                        .background(
                                            RoundedRectangle(cornerRadius: 8)
                                                .fill(Color("DeepWarmOrange").opacity(0.3))
                                        )
                                }
                            }
                            .frame(height: 50)
                        }
                        .padding(.bottom, 20)
                    }
                } else {
                    Spacer()
                    
                    VStack(spacing: 20) {
                        Text("Echo Sequence Trials")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 32)
                        
                        Text("Watch the sequence and replicate it!")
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
            }
        }
        .navigationBarHidden(true)
        .sheet(isPresented: $showResults) {
            GameResultsView(
                score: gameLogic.score,
                fragments: calculateFragments(),
                onDismiss: {
                    gameState.completeLevel(
                        game: .echoSequence,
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

struct EchoSymbol: Hashable {
    let id: Int
    let icon: String
    let color: Color
    
    static func == (lhs: EchoSymbol, rhs: EchoSymbol) -> Bool {
        lhs.id == rhs.id
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

struct EchoSymbolButton: View {
    let symbol: EchoSymbol
    let isHighlighted: Bool
    let isEnabled: Bool
    let action: () -> Void
    
    @State private var scale: CGFloat = 1.0
    
    var body: some View {
        Button(action: action) {
            ZStack {
                RoundedRectangle(cornerRadius: 20)
                    .fill(
                        isHighlighted
                            ? symbol.color.opacity(0.9)
                            : Color("NightBlue").opacity(0.6)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(
                                isHighlighted ? Color("NeonYellow") : symbol.color.opacity(0.5),
                                lineWidth: isHighlighted ? 4 : 2
                            )
                    )
                    .shadow(color: isHighlighted ? Color("NeonYellow") : Color.clear, radius: 15)
                
                Text(symbol.icon)
                    .font(.system(size: 50))
            }
            .aspectRatio(1, contentMode: .fit)
            .scaleEffect(scale)
        }
        .disabled(!isEnabled)
        .onChange(of: isHighlighted) { highlighted in
            if highlighted {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) {
                    scale = 1.15
                }
            } else {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) {
                    scale = 1.0
                }
            }
        }
    }
}

class EchoSequenceGameLogic: ObservableObject {
    @Published var score = 0
    @Published var currentRound = 0
    @Published var totalRounds = 5
    @Published var isPlaying = false
    @Published var gameEnded = false
    @Published var statusMessage = ""
    @Published var highlightedSymbol: EchoSymbol?
    @Published var isInputMode = false
    @Published var playerSequence: [EchoSymbol] = []
    @Published var symbols: [EchoSymbol] = []
    
    private var targetSequence: [EchoSymbol] = []
    private var sequenceLength = 3
    private var difficulty: Difficulty = .easy
    private var level = 1
    
    func startGame(difficulty: Difficulty, level: Int) {
        self.difficulty = difficulty
        self.level = level
        
        // Scaled for 10 levels (originally was for 5)
        switch difficulty {
        case .easy:
            sequenceLength = min(3 + level / 2, 8)
            totalRounds = 5
        case .medium:
            sequenceLength = min(4 + level / 2, 9)
            totalRounds = 6
        case .hard:
            sequenceLength = min(5 + level / 2, 10)
            totalRounds = 7
        }
        
        score = 0
        currentRound = 0
        isPlaying = true
        gameEnded = false
        
        createSymbols()
        startNewRound()
    }
    
    private func createSymbols() {
        let icons = ["★", "◆", "●", "■", "▲", "♦︎", "◉", "▼", "◀︎"]
        let colors: [Color] = [
            Color("DeepWarmOrange"),
            Color.purple,
            Color.blue,
            Color.green,
            Color.pink,
            Color.cyan,
            Color.red,
            Color.yellow,
            Color.mint
        ]
        
        let symbolCount = min(6 + difficulty.rawValue.count, 9)
        
        symbols = (0..<symbolCount).map { index in
            EchoSymbol(id: index, icon: icons[index], color: colors[index])
        }
    }
    
    private func startNewRound() {
        currentRound += 1
        playerSequence = []
        targetSequence = []
        isInputMode = false
        statusMessage = "Watch the pattern..."
        
        // Generate random sequence
        for _ in 0..<sequenceLength {
            if let randomSymbol = symbols.randomElement() {
                targetSequence.append(randomSymbol)
            }
        }
        
        // Show sequence
        showSequence()
    }
    
    private func showSequence() {
        var delay: Double = 0.5
        
        for symbol in targetSequence {
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
                self?.highlightedSymbol = symbol
            }
            
            delay += 0.5
            
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
                self?.highlightedSymbol = nil
            }
            
            delay += 0.3
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + delay + 0.5) { [weak self] in
            self?.isInputMode = true
            self?.statusMessage = "Now replicate the pattern!"
        }
    }
    
    func symbolTapped(_ symbol: EchoSymbol) {
        guard isInputMode else { return }
        
        playerSequence.append(symbol)
        highlightedSymbol = symbol
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { [weak self] in
            self?.highlightedSymbol = nil
        }
        
        // Check if sequence matches so far
        let currentIndex = playerSequence.count - 1
        
        if playerSequence[currentIndex].id != targetSequence[currentIndex].id {
            // Wrong input
            statusMessage = "Incorrect! Try again."
            score = max(0, score - 10)
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
                self?.playerSequence = []
                self?.showSequence()
            }
            return
        }
        
        // Check if sequence is complete
        if playerSequence.count == targetSequence.count {
            // Correct complete sequence
            statusMessage = "Perfect!"
            score += 50 + (sequenceLength * 10)
            
            if currentRound >= totalRounds {
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
                    self?.endGame()
                }
            } else {
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
                    self?.startNewRound()
                }
            }
        }
    }
    
    private func endGame() {
        gameEnded = true
    }
}

