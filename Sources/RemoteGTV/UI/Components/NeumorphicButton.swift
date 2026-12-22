import SwiftUI
import AppKit

/// Lightweight, machined-aluminum tactile button style with spring press physics,
/// specular chamfer edge, and optional keyboard-driven pressed state.
struct TactileButtonStyle<S: InsettableShape>: ButtonStyle {
    let width: CGFloat
    let height: CGFloat
    let shape: S
    var isExternallyPressed: Bool = false
    
    @State private var isHovering: Bool = false
    
    func makeBody(configuration: Self.Configuration) -> some View {
        let active = configuration.isPressed || isExternallyPressed
        
        return configuration.label
            .frame(width: width, height: height)
            .background(
                shape
                    .fill(active ? Theme.Gradients.keyPressed : (isHovering ? Theme.Gradients.keyHover : Theme.Gradients.keyNormal))
            )
            .overlay(
                shape
                    .strokeBorder(
                        active
                            ? LinearGradient(colors: [Theme.Colors.accent.opacity(0.45), Theme.Colors.rimLight], startPoint: .topLeading, endPoint: .bottomTrailing)
                            : (isHovering ? Theme.Gradients.chamferRimHover : Theme.Gradients.chamferRim),
                        lineWidth: 1
                    )
            )
            .shadow(
                color: active ? Color.clear : Theme.Colors.dropShadow,
                radius: isHovering ? 6 : 4,
                x: 0,
                y: isHovering ? 3 : 2
            )
            .scaleEffect(active ? 0.93 : (isHovering ? 1.025 : 1.0))
            .brightness(active ? 0.04 : 0)
            .animation(Theme.Animations.press, value: active)
            .animation(Theme.Animations.hover, value: isHovering)
            .onHover { hovering in
                isHovering = hovering
                if hovering { NSCursor.pointingHand.push() } else { NSCursor.pop() }
            }
    }
}
