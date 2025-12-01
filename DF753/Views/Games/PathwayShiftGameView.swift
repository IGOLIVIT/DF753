//
//  PathwayShiftGameView.swift
//  DF753
//

import SwiftUI
import Combine

struct PathwayShiftGameView: View {
    @EnvironmentObject var gameState: GameState
    @Environment(\.presentationMode) var presentationMode
    
    let difficulty: Difficulty
    let level: Int
    
    @StateObject private var gameLogic = PathwayShiftGameLogic()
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
                        
                        Text("Aligned: \(gameLogic.alignedPaths)/\(gameLogic.targetPaths)")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(Color("NeonYellow"))
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 20)
                
                // Game Area
                if gameLogic.isPlaying {
                    ScrollView {
                        VStack(spacing: 20) {
                            ForEach(0..<gameLogic.lanes.count, id: \.self) { index in
                                PathwayLane(
                                    lane: gameLogic.lanes[index],
                                    targetPosition: gameLogic.targetPositions[index],
                                    onSwipe: { direction in
                                        gameLogic.shiftLane(index, direction: direction)
                                    }
                                )
                            }
                        }
                        .padding(.horizontal, 24)
                    }
                } else {
                    Spacer()
                    
                    VStack(spacing: 20) {
                        Text("Pathway Shift Challenge")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 32)
                        
                        Text("Swipe lanes to align pathways!")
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
                
                if gameLogic.isPlaying {
                    Text("Swipe lanes left or right to align")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white.opacity(0.6))
                        .padding(.bottom, 20)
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
                        game: .pathwayShift,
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

struct PathwayLane: View {
    let lane: LaneState
    let targetPosition: Int
    let onSwipe: (SwipeDirection) -> Void
    
    @State private var dragOffset: CGFloat = 0
    
    var body: some View {
        GeometryReader { geometry in
            let segmentWidth = geometry.size.width / CGFloat(lane.segments.count)
            
            ZStack(alignment: .leading) {
                // Background
                RoundedRectangle(cornerRadius: 15)
                    .fill(Color("NightBlue").opacity(0.6))
                    .overlay(
                        RoundedRectangle(cornerRadius: 15)
                            .stroke(Color("DeepWarmOrange").opacity(0.5), lineWidth: 2)
                    )
                
                // Target indicator
                Circle()
                    .fill(Color("NeonYellow").opacity(0.3))
                    .frame(width: segmentWidth * 0.8, height: 50)
                    .position(x: segmentWidth * CGFloat(targetPosition) + segmentWidth / 2, y: 35)
                
                // Segments
                HStack(spacing: 0) {
                    ForEach(0..<lane.segments.count, id: \.self) { index in
                        let adjustedIndex = (index + lane.offset) % lane.segments.count
                        PathwaySegment(
                            type: lane.segments[adjustedIndex],
                            isAligned: adjustedIndex == targetPosition
                        )
                        .frame(width: segmentWidth)
                    }
                }
            }
            .frame(height: 70)
            .offset(x: dragOffset)
            .gesture(
                DragGesture()
                    .onChanged { gesture in
                        dragOffset = gesture.translation.width
                    }
                    .onEnded { gesture in
                        let threshold: CGFloat = 50
                        
                        if gesture.translation.width > threshold {
                            onSwipe(.right)
                        } else if gesture.translation.width < -threshold {
                            onSwipe(.left)
                        }
                        
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            dragOffset = 0
                        }
                    }
            )
        }
        .frame(height: 70)
    }
}

struct PathwaySegment: View {
    let type: SegmentType
    let isAligned: Bool
    
    var body: some View {
        ZStack {
            if type == .active {
                RoundedRectangle(cornerRadius: 10)
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color("DeepWarmOrange"),
                                Color("DeepWarmOrange").opacity(0.7)
                            ]),
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .padding(8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(isAligned ? Color("NeonYellow") : Color.clear, lineWidth: 3)
                            .padding(8)
                    )
                    .shadow(color: isAligned ? Color("NeonYellow") : Color.clear, radius: 10)
            }
        }
    }
}

enum SwipeDirection {
    case left, right
}

enum SegmentType {
    case empty, active
}

struct LaneState {
    var segments: [SegmentType]
    var offset: Int = 0
}

class PathwayShiftGameLogic: ObservableObject {
    @Published var score = 0
    @Published var alignedPaths = 0
    @Published var targetPaths = 0
    @Published var lanes: [LaneState] = []
    @Published var targetPositions: [Int] = []
    @Published var isPlaying = false
    @Published var gameEnded = false
    
    private var difficulty: Difficulty = .easy
    private var level = 1
    private var timer: Timer?
    
    func startGame(difficulty: Difficulty, level: Int) {
        self.difficulty = difficulty
        self.level = level
        
        let numLanes: Int
        let segmentsPerLane: Int
        
        // Scaled for 10 levels (originally was for 5)
        switch difficulty {
        case .easy:
            numLanes = min(3 + level / 2, 8)
            segmentsPerLane = 5
            targetPaths = min(3, numLanes - 1)
        case .medium:
            numLanes = min(4 + level / 2, 9)
            segmentsPerLane = 6
            targetPaths = min(4, numLanes - 1)
        case .hard:
            numLanes = min(5 + level / 2, 10)
            segmentsPerLane = 7
            targetPaths = min(5, numLanes - 1)
        }
        
        score = 0
        alignedPaths = 0
        lanes = []
        targetPositions = []
        isPlaying = true
        gameEnded = false
        
        // Create lanes
        for _ in 0..<numLanes {
            var segments: [SegmentType] = Array(repeating: .empty, count: segmentsPerLane)
            let activeIndex = Int.random(in: 0..<segmentsPerLane)
            segments[activeIndex] = .active
            
            let lane = LaneState(segments: segments, offset: Int.random(in: 0..<segmentsPerLane))
            lanes.append(lane)
            
            targetPositions.append(Int.random(in: 0..<segmentsPerLane))
        }
        
        checkAlignment()
    }
    
    func shiftLane(_ index: Int, direction: SwipeDirection) {
        guard isPlaying && !gameEnded else { return }
        
        switch direction {
        case .left:
            lanes[index].offset = (lanes[index].offset + 1) % lanes[index].segments.count
        case .right:
            lanes[index].offset = (lanes[index].offset - 1 + lanes[index].segments.count) % lanes[index].segments.count
        }
        
        checkAlignment()
    }
    
    private func checkAlignment() {
        var aligned = 0
        
        for (index, lane) in lanes.enumerated() {
            let targetPos = targetPositions[index]
            let adjustedIndex = (targetPos + lane.offset) % lane.segments.count
            
            if lane.segments[adjustedIndex] == .active {
                aligned += 1
            }
        }
        
        alignedPaths = aligned
        
        if aligned >= targetPaths {
            score = 100 + (aligned * 20) + (level * 10)
            endGame()
        }
    }
    
    private func endGame() {
        timer?.invalidate()
        timer = nil
        gameEnded = true
    }
}

