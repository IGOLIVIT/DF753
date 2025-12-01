//
//  GameState.swift
//  DF753
//

import Foundation
import Combine

class GameState: ObservableObject {
    @Published var progress: GameProgress
    @Published var hasCompletedOnboarding: Bool
    @Published var currentSessionStartTime: Date?
    
    private var sessionTimer: Timer?
    
    init() {
        self.progress = UserDefaults.standard.loadProgress()
        self.hasCompletedOnboarding = UserDefaults.standard.bool(forKey: "hasCompletedOnboarding")
    }
    
    func completeOnboarding() {
        hasCompletedOnboarding = true
        UserDefaults.standard.set(true, forKey: "hasCompletedOnboarding")
    }
    
    func startSession() {
        currentSessionStartTime = Date()
    }
    
    func endSession() {
        if let startTime = currentSessionStartTime {
            let sessionDuration = Date().timeIntervalSince(startTime)
            progress.totalPlayTime += sessionDuration
            saveProgress()
        }
        currentSessionStartTime = nil
    }
    
    func completeLevel(game: MiniGame, difficulty: Difficulty, level: Int, score: Int) {
        let baseFragments = 10
        let fragments = baseFragments * difficulty.fragmentsMultiplier
        progress.completeLevel(game: game, difficulty: difficulty, level: level, score: score, fragments: fragments)
        saveProgress()
    }
    
    func getLevelProgress(game: MiniGame, difficulty: Difficulty, level: Int) -> LevelProgress {
        return progress.getLevelProgress(game: game, difficulty: difficulty, level: level)
    }
    
    func resetAllProgress() {
        progress = GameProgress()
        UserDefaults.standard.resetProgress()
    }
    
    private func saveProgress() {
        UserDefaults.standard.saveProgress(progress)
    }
    
    func formattedPlayTime() -> String {
        let hours = Int(progress.totalPlayTime) / 3600
        let minutes = Int(progress.totalPlayTime) / 60 % 60
        
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
}

