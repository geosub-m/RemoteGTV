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
                .shadow(color: Color.black.opacity(0.45), radius: 10, x: 0, y: 5)
                .frame(width: 184, height: 184)
            
            // Subtle inner recessed ring
            Circle()
                .strokeBorder(Color.white.opacity(0.04), lineWidth: 1)
                .frame(width: 168, height: 168)
            
            // Navigation controls (exact same 5-button layout, compact proportions)
            VStack(spacing: 6) {
                NavButton(
                    icon: "chevron.up",
                    isExternallyPressed: activeKey == .dpadUp,
                    action: { onKey(.dpadUp) }
                )
                
                HStack(spacing: 6) {
                    NavButton(
                        icon: "chevron.left",
                        isExternallyPressed: activeKey == .dpadLeft,
                        action: { onKey(.dpadLeft) }
                    )
                    
                    Button(action: { onKey(.dpadCenter) }) {
                        Text("OK")
                            .font(.system(size: 12, weight: .semibold, design: .rounded))
                            .tracking(0.5)
                            .foregroundColor(Theme.Colors.textPrimary)
                    }
                    .buttonStyle(
                        TactileButtonStyle(
                            width: 58,
                            height: 58,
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
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(Theme.Colors.textPrimary.opacity(0.88))
        }
        .buttonStyle(
            TactileButtonStyle(
                width: 42,
                height: 42,
                shape: RoundedRectangle(cornerRadius: 11, style: .continuous),
                isExternallyPressed: isExternallyPressed
            )
        )
    }
}
