import SwiftUI

struct DirectionalPad: View {
    let activeKey: Keycode?
    let onKey: (Keycode) -> Void
    
    var body: some View {
        ZStack {
            // Outer machined aluminum clickpad dish
            Circle()
                .fill(
                    LinearGradient(
                        colors: [Theme.Colors.dishOuter, Theme.Colors.dishInner],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    Circle()
                        .strokeBorder(
                            LinearGradient(
                                colors: [Color.white.opacity(0.13), Color.white.opacity(0.02), Color.black.opacity(0.6)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1.2
                        )
                )
                .shadow(color: Color.black.opacity(0.45), radius: 9, x: 0, y: 4)
                .frame(width: 162, height: 162)
            
            // Subtle inner recessed ring
            Circle()
                .strokeBorder(Color.white.opacity(0.04), lineWidth: 1)
                .frame(width: 148, height: 148)
            
            // Navigation controls (exact same 5-button layout, ultra-compact proportions)
            VStack(spacing: 5) {
                NavButton(
                    icon: "chevron.up",
                    isExternallyPressed: activeKey == .dpadUp,
                    action: { onKey(.dpadUp) }
                )
                
                HStack(spacing: 5) {
                    NavButton(
                        icon: "chevron.left",
                        isExternallyPressed: activeKey == .dpadLeft,
                        action: { onKey(.dpadLeft) }
                    )
                    
                    Button(action: { onKey(.dpadCenter) }) {
                        Text("OK")
                            .font(.system(size: 11.5, weight: .semibold, design: .rounded))
                            .tracking(0.4)
                            .foregroundColor(Theme.Colors.textPrimary)
                    }
                    .buttonStyle(
                        TactileButtonStyle(
                            width: 50,
                            height: 50,
                            shape: Circle(),
                            isExternallyPressed: activeKey == .dpadCenter
                        )
                    )
                    .help("Select / OK (Enter)")
                    
                    NavButton(
                        icon: "chevron.right",
                        isExternallyPressed: activeKey == .dpadRight,
                        action: { onKey(.dpadRight) }
                    )
                }
                
                NavButton(
                    icon: "chevron.down",
                    isExternallyPressed: activeKey == .dpadDown,
                    action: { onKey(.dpadDown) }
                )
            }
        }
    }
}

private struct NavButton: View {
    let icon: String
    let isExternallyPressed: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 13.5, weight: .semibold))
                .foregroundColor(Theme.Colors.textPrimary.opacity(0.88))
        }
        .buttonStyle(
            TactileButtonStyle(
                width: 37,
                height: 37,
                shape: RoundedRectangle(cornerRadius: 10, style: .continuous),
                isExternallyPressed: isExternallyPressed
            )
        )
    }
}
