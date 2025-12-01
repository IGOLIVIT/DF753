//
//  GameData.swift
//  DF753
//

import Foundation
import SwiftUI

// MARK: - Game Types
enum MiniGame: String, Codable, CaseIterable {
    case pulseGrid = "Pulse Grid Escape"
    case pathwayShift = "Pathway Shift Challenge"
    case echoSequence = "Echo Sequence Trials"
    
    var icon: String {
        switch self {
        case .pulseGrid: return "square.grid.3x3.fill"
        case .pathwayShift: return "arrow.left.arrow.right"
        case .echoSequence: return "waveform.circle.fill"
        }
    }
    
    var description: String {
        switch self {
        case .pulseGrid: return "Tap glowing tiles before they fade"
        case .pathwayShift: return "Align pathways by shifting lanes"
        case .echoSequence: return "Replicate the glowing patterns"
        }
    }
}

enum Difficulty: String, Codable, CaseIterable {
    case easy = "Easy"
    case medium = "Medium"
    case hard = "Hard"
    
    var fragmentsMultiplier: Int {
        switch self {
        case .easy: return 1
        case .medium: return 2
        case .hard: return 3
        }
    }
}

// MARK: - Progress Data
struct LevelProgress: Codable {
    var isCompleted: Bool = false
    var bestScore: Int = 0
    var fragmentsEarned: Int = 0
}

struct GameProgress: Codable {
    var levels: [String: LevelProgress] = [:] // Key: "game_difficulty_level"
    var totalFragments: Int = 0
    var totalPlayTime: TimeInterval = 0
    var gamesPlayed: Int = 0
    var levelsCompleted: Int = 0
    
    mutating func completeLevel(game: MiniGame, difficulty: Difficulty, level: Int, score: Int, fragments: Int) {
        let key = "\(game.rawValue)_\(difficulty.rawValue)_\(level)"
        
        if levels[key] == nil {
            levels[key] = LevelProgress()
        }
        
        if !levels[key]!.isCompleted {
            levelsCompleted += 1
        }
        
        levels[key]?.isCompleted = true
        
        if score > levels[key]!.bestScore {
            levels[key]?.bestScore = score
        }
        
        levels[key]?.fragmentsEarned += fragments
        totalFragments += fragments
        gamesPlayed += 1
    }
    
    func getLevelProgress(game: MiniGame, difficulty: Difficulty, level: Int) -> LevelProgress {
        let key = "\(game.rawValue)_\(difficulty.rawValue)_\(level)"
        return levels[key] ?? LevelProgress()
    }
}

// MARK: - UserDefaults Extension
extension UserDefaults {
    private static let progressKey = "pathwayQuestProgress"
    
    func saveProgress(_ progress: GameProgress) {
        if let encoded = try? JSONEncoder().encode(progress) {
            set(encoded, forKey: UserDefaults.progressKey)
        }
    }
    
    func loadProgress() -> GameProgress {
        if let data = data(forKey: UserDefaults.progressKey),
           let progress = try? JSONDecoder().decode(GameProgress.self, from: data) {
            return progress
        }
        return GameProgress()
    }
    
    func resetProgress() {
        removeObject(forKey: UserDefaults.progressKey)
    }
}

