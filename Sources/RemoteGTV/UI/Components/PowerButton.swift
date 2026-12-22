import SwiftUI
import AppKit

struct PowerButton: View {
    var isExternallyPressed: Bool = false
    let action: () -> Void
    
    @State private var isHovered = false
    
    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(red: 0.94, green: 0.25, blue: 0.24),
                                Color(red: 0.72, green: 0.11, blue: 0.12)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay(
                        Circle()
                            .strokeBorder(
                                LinearGradient(
                                    colors: [Color.white.opacity(isHovered ? 0.38 : 0.24), Color.black.opacity(0.45)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1
                            )
                    )
                    .shadow(
                        color: Color(red: 0.95, green: 0.2, blue: 0.2).opacity(isExternallyPressed ? 0.65 : (isHovered ? 0.5 : 0.28)),
                        radius: isHovered || isExternallyPressed ? 9 : 5,
                        x: 0,
                        y: isHovered ? 3 : 2
                    )
                
                Image(systemName: "power")
                    .font(.system(size: 13.5, weight: .bold))
                    .foregroundColor(.white.opacity(0.95))
            }
            .frame(width: 32, height: 32)
        }
        .buttonStyle(PowerPressStyle(isHovered: isHovered, isExternallyPressed: isExternallyPressed))
        .help("Power ON / OFF (P)")
        .onHover { inside in
            isHovered = inside
            if inside { NSCursor.pointingHand.push() } else { NSCursor.pop() }
        }
    }
}

private struct PowerPressStyle: ButtonStyle {
    let isHovered: Bool
    let isExternallyPressed: Bool
    
    func makeBody(configuration: Self.Configuration) -> some View {
        let active = configuration.isPressed || isExternallyPressed
        return configuration.label
            .scaleEffect(active ? 0.90 : (isHovered ? 1.06 : 1.0))
            .brightness(active ? 0.08 : 0)
            .animation(Theme.Animations.press, value: active)
            .animation(Theme.Animations.hover, value: isHovered)
    }
}
