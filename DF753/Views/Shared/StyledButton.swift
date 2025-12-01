//
//  StyledButton.swift
//  DF753
//

import SwiftUI

struct StyledButton: View {
    let title: String
    let action: () -> Void
    var style: ButtonStyleType = .primary
    var width: CGFloat? = nil
    var height: CGFloat = 50
    
    enum ButtonStyleType {
        case primary
        case secondary
        case accent
    }
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(textColor)
                .frame(maxWidth: width ?? .infinity)
                .frame(height: height)
                .background(backgroundColor)
                .cornerRadius(15)
                .overlay(
                    RoundedRectangle(cornerRadius: 15)
                        .stroke(borderColor, lineWidth: 2)
                )
                .shadow(color: shadowColor, radius: 8, x: 0, y: 4)
        }
    }
    
    private var backgroundColor: Color {
        switch style {
        case .primary:
            return Color("DeepWarmOrange")
        case .secondary:
            return Color("NightBlue")
        case .accent:
            return Color("NeonYellow")
        }
    }
    
    private var textColor: Color {
        switch style {
        case .primary, .secondary:
            return .white
        case .accent:
            return Color("NightBlue")
        }
    }
    
    private var borderColor: Color {
        switch style {
        case .primary:
            return Color("NeonYellow").opacity(0.3)
        case .secondary:
            return Color("DeepWarmOrange").opacity(0.5)
        case .accent:
            return Color("DeepWarmOrange")
        }
    }
    
    private var shadowColor: Color {
        return Color.black.opacity(0.2)
    }
}

struct GradientBackground: View {
    var colors: [Color] = [Color("NightBlue"), Color("DeepWarmOrange").opacity(0.3), Color("NightBlue")]
    
    var body: some View {
        LinearGradient(
            gradient: Gradient(colors: colors),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }
}

struct FragmentDisplay: View {
    let count: Int
    var size: CGFloat = 24
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "sparkles")
                .font(.system(size: size))
                .foregroundColor(Color("NeonYellow"))
            
            Text("\(count)")
                .font(.system(size: size - 4, weight: .bold))
                .foregroundColor(.white)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(
            Capsule()
                .fill(Color("NightBlue").opacity(0.7))
                .overlay(
                    Capsule()
                        .stroke(Color("NeonYellow").opacity(0.5), lineWidth: 2)
                )
        )
    }
}

struct LevelCard: View {
    let level: Int
    let isCompleted: Bool
    let isLocked: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                ZStack {
                    Circle()
                        .fill(isLocked ? Color.gray.opacity(0.3) : Color("DeepWarmOrange"))
                        .frame(width: 60, height: 60)
                    
                    if isCompleted {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 30))
                            .foregroundColor(Color("NeonYellow"))
                    } else if isLocked {
                        Image(systemName: "lock.fill")
                            .font(.system(size: 24))
                            .foregroundColor(.white.opacity(0.5))
                    } else {
                        Text("\(level)")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.white)
                    }
                }
                
                Text("Level \(level)")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white)
            }
        }
        .disabled(isLocked)
    }
}

