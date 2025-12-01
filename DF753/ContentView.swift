//
//  ContentView.swift
//  DF753
//
//  Created by IGOR on 29/11/2025.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var gameState = GameState()
    
    var body: some View {
        ZStack {
            if !gameState.hasCompletedOnboarding {
                OnboardingView()
                    .environmentObject(gameState)
            } else {
                MainMenuView()
                    .environmentObject(gameState)
            }
        }
        .preferredColorScheme(.dark)
    }
}

#Preview {
    ContentView()
}
