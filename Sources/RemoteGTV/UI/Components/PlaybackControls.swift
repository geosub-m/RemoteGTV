import SwiftUI

struct PlaybackControls: View {
    let activeKey: Keycode?
    let onKey: (Keycode) -> Void
    
    var body: some View {
        VStack(spacing: 7) {
            HStack(spacing: 7) {
                FuncButton(
                    icon: "house.fill",
                    label: "Home",
                    tooltip: "Home (H)",
                    isExternallyPressed: activeKey == .home,
                    action: { onKey(.home) }
                )
                FuncButton(
                    icon: "playpause.fill",
                    label: "Play/Pause",
                    tooltip: "Play / Pause (Space)",
                    isExternallyPressed: activeKey == .playPause,
                    action: { onKey(.playPause) }
                )
                FuncButton(
                    icon: "arrow.uturn.backward",
                    label: "Back",
                    tooltip: "Back (Esc)",
                    isExternallyPressed: activeKey == .back,
                    action: { onKey(.back) }
                )
            }
            
            HStack(spacing: 7) {
                FuncButton(
                    icon: "speaker.wave.1.fill",
                    label: "Vol -",
                    tooltip: "Volume Down",
                    isExternallyPressed: activeKey == .volumeDown,
                    action: { onKey(.volumeDown) }
                )
                FuncButton(
                    icon: "speaker.slash.fill",
                    label: "Mute",
                    tooltip: "Mute",
                    isExternallyPressed: activeKey == .mute,
                    action: { onKey(.mute) }
                )
                FuncButton(
                    icon: "speaker.wave.3.fill",
                    label: "Vol +",
                    tooltip: "Volume Up",
                    isExternallyPressed: activeKey == .volumeUp,
                    action: { onKey(.volumeUp) }
                )
            }
        }
    }
}

private struct FuncButton: View {
    let icon: String
    let label: String
    let tooltip: String
    let isExternallyPressed: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 3.5) {
                Image(systemName: icon)
                    .font(.system(size: 12.5, weight: .medium))
                    .foregroundColor(Theme.Colors.textPrimary)
                Text(label)
                    .font(.system(size: 8.8, weight: .medium, design: .rounded))
                    .foregroundColor(Theme.Colors.textSecondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .padding(.horizontal, 2)
        }
        .buttonStyle(
            TactileButtonStyle(
                width: 54,
                height: 46,
                shape: RoundedRectangle(cornerRadius: 10, style: .continuous),
                isExternallyPressed: isExternallyPressed
            )
        )
        .help(tooltip)
    }
}
