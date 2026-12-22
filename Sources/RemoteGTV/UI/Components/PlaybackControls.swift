import SwiftUI

struct PlaybackControls: View {
    let activeKey: Keycode?
    let onKey: (Keycode) -> Void
    
    var body: some View {
        VStack(spacing: 10) {
            HStack(spacing: 10) {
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
            
            HStack(spacing: 10) {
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
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 13.5, weight: .medium))
                    .foregroundColor(Theme.Colors.textPrimary)
                Text(label)
                    .font(.system(size: 9.5, weight: .medium, design: .rounded))
                    .foregroundColor(Theme.Colors.textSecondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
            }
        }
        .buttonStyle(
            TactileButtonStyle(
                width: 62,
                height: 52,
                shape: RoundedRectangle(cornerRadius: 11, style: .continuous),
                isExternallyPressed: isExternallyPressed
            )
        )
        .help(tooltip)
    }
}
