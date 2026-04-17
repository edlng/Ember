//
//  EmojiBadges.swift
//  Ember
//
//  Reusable emoji badge views.
//

import SwiftUI

// Downward-pointing triangle for the pin tail
private struct PinTail: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.closeSubpath()
        return path
    }
}

// Stylized emoji marker with a pin-pointer tail
struct EmojiBadge: View {
    let emoji: String
    var body: some View {
        VStack(spacing: -1) {
            ZStack {
                Circle()
                    .fill(Color(.systemBackground))
                    .frame(width: 36, height: 36)
                    .shadow(color: .black.opacity(0.18), radius: 5, x: 0, y: 2)
                Text(emoji)
                    .font(.system(size: 20))
            }
            PinTail()
                .fill(Color(.systemBackground))
                .frame(width: 10, height: 7)
                .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 2)
        }
    }
}

// Live preview marker at user location for the currently selected emoji
struct PreviewEmojiBadge: View {
    let emoji: String
    var body: some View {
        VStack(spacing: -1) {
            ZStack {
                Circle()
                    .fill(Color(.systemBackground).opacity(0.85))
                    .frame(width: 40, height: 40)
                    .overlay(
                        Circle().stroke(Color.accentColor.opacity(0.6), lineWidth: 2)
                    )
                    .shadow(color: .black.opacity(0.12), radius: 4, x: 0, y: 2)
                Text(emoji)
                    .font(.system(size: 22))
            }
            PinTail()
                .fill(Color(.systemBackground).opacity(0.85))
                .frame(width: 10, height: 7)
        }
    }
}

// Animated pop-out badge used when a fake pin is hit by the pulse
struct PopEmojiBadge: View {
    let emoji: String
    var onDone: () -> Void
    @State private var scale: CGFloat = 0.6
    @State private var opacity: Double = 0.0

    var body: some View {
        VStack(spacing: -1) {
            ZStack {
                Circle()
                    .fill(Color(.systemBackground))
                    .frame(width: 48, height: 48)
                    .shadow(color: .black.opacity(0.2), radius: 6, x: 0, y: 3)
                Text(emoji)
                    .font(.system(size: 26))
            }
            PinTail()
                .fill(Color(.systemBackground))
                .frame(width: 12, height: 8)
        }
        .scaleEffect(scale)
        .opacity(opacity)
        .onAppear {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.7, blendDuration: 0)) {
                scale = 1.2
                opacity = 1.0
            }
            withAnimation(.easeOut(duration: 0.25).delay(0.35)) {
                scale = 1.0
            }
            withAnimation(.easeOut(duration: 0.4).delay(0.9)) {
                opacity = 0.0
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.3) {
                onDone()
            }
        }
    }
}
