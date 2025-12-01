//
//  GameResultsView.swift
//  DF753
//

import SwiftUI

struct GameResultsView: View {
    @EnvironmentObject var gameState: GameState
    let score: Int
    let fragments: Int
    let onDismiss: () -> Void
    
    @State private var showFragments = false
    @State private var animateScore = false
    @State private var particleOffsets: [CGSize] = []
    
    var body: some View {
        ZStack {
            GradientBackground(colors: [
                Color("NightBlue"),
                Color("DeepWarmOrange").opacity(0.4),
                Color("NightBlue")
            ])
            
            VStack(spacing: 30) {
                Spacer()
                
                // Completion Icon
                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(
                                gradient: Gradient(colors: [
                                    Color("DeepWarmOrange").opacity(0.4),
                                    Color.clear
                                ]),
                                center: .center,
                                startRadius: 20,
                                endRadius: 100
                            )
                        )
                        .frame(width: 200, height: 200)
                    
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 100))
                        .foregroundColor(Color("NeonYellow"))
                        .scaleEffect(animateScore ? 1.0 : 0.5)
                }
                
                // Title
                Text("Level Complete!")
                    .font(.system(size: 36, weight: .bold))
                    .foregroundColor(.white)
                    .opacity(animateScore ? 1.0 : 0.0)
                
                // Score
                VStack(spacing: 16) {
                    Text("Score")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.white.opacity(0.7))
                    
                    Text("\(score)")
                        .font(.system(size: 48, weight: .bold))
                        .foregroundColor(Color("DeepWarmOrange"))
                        .scaleEffect(animateScore ? 1.0 : 0.0)
                }
                .padding(.vertical, 20)
                .frame(maxWidth: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color("NightBlue").opacity(0.5))
                        .overlay(
                            RoundedRectangle(cornerRadius: 20)
                                .stroke(Color("DeepWarmOrange").opacity(0.5), lineWidth: 2)
                        )
                )
                .padding(.horizontal, 32)
                
                // Fragments Earned
                if showFragments {
                    HStack(spacing: 12) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 32))
                            .foregroundColor(Color("NeonYellow"))
                        
                        Text("+\(fragments)")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(.white)
                        
                        Text("Fragments")
                            .font(.system(size: 20, weight: .medium))
                            .foregroundColor(.white.opacity(0.8))
                    }
                    .transition(.scale.combined(with: .opacity))
                }
                
                Spacer()
                
                // Continue Button
                StyledButton(title: "Continue", action: onDismiss)
                    .padding(.horizontal, 32)
                    .padding(.bottom, 40)
                    .opacity(showFragments ? 1.0 : 0.0)
            }
            
            // Particle effects
            ForEach(0..<particleOffsets.count, id: \.self) { index in
                Image(systemName: "sparkle")
                    .font(.system(size: 20))
                    .foregroundColor(Color("NeonYellow"))
                    .offset(particleOffsets[index])
                    .opacity(0)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                animateScore = true
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                    showFragments = true
                }
                
                // Create particle effects
                createParticles()
            }
        }
    }
    
    private func createParticles() {
        particleOffsets = (0..<15).map { _ in
            CGSize(
                width: CGFloat.random(in: -150...150),
                height: CGFloat.random(in: -150...150)
            )
        }
    }
}

