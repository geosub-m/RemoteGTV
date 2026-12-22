import SwiftUI
import Network
import AppKit

struct DeviceListOverlay: View {
    @ObservedObject var network = NetworkManager.shared
    
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Text("Select Android TV")
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundColor(Theme.Colors.textPrimary)
                Spacer()
                if network.hasSavedDevice {
                    Button(action: { network.closeDevicePicker() }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 15))
                            .foregroundColor(Theme.Colors.textSecondary)
                    }
                    .buttonStyle(.plain)
                    .onHover { inside in
                        if inside { NSCursor.pointingHand.push() } else { NSCursor.pop() }
                    }
                }
            }
            
            if network.discoveredDevices.isEmpty {
                HStack(spacing: 8) {
                    ProgressView()
                        .controlSize(.small)
                    Text("Searching network...")
                        .font(.system(size: 12, design: .rounded))
                        .foregroundColor(Theme.Colors.textSecondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 18)
            } else {
                ScrollView {
                    VStack(spacing: 6) {
                        ForEach(network.discoveredDevices, id: \.endpoint) { result in
                            Button(action: {
                                network.connect(to: result.endpoint)
                            }) {
                                HStack(spacing: 10) {
                                    Image(systemName: "tv.fill")
                                        .font(.system(size: 13))
                                        .foregroundColor(Theme.Colors.accent)
                                    Text(name(for: result.endpoint))
                                        .font(.system(size: 12, weight: .medium, design: .rounded))
                                        .foregroundColor(Theme.Colors.textPrimary)
                                        .lineLimit(1)
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 10, weight: .semibold))
                                        .foregroundColor(Theme.Colors.textSecondary)
                                }
                                .padding(.horizontal, 12)
                                .padding(.vertical, 9)
                                .background(
                                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                                        .fill(Color.white.opacity(0.06))
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                                        .strokeBorder(Color.white.opacity(0.08), lineWidth: 1)
                                )
                            }
                            .buttonStyle(.plain)
                            .onHover { inside in
                                if inside { NSCursor.pointingHand.push() } else { NSCursor.pop() }
                            }
                        }
                    }
                }
                .frame(maxHeight: 160)
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Theme.Colors.chassisTop)
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .strokeBorder(Theme.Gradients.chamferRim, lineWidth: 1)
                )
                .shadow(color: Color.black.opacity(0.6), radius: 16, x: 0, y: 8)
        )
        .padding(.horizontal, 12)
    }
    
    private func name(for endpoint: NWEndpoint) -> String {
        if case .service(let name, _, _, _) = endpoint {
            return name
        }
        return "Unknown Device"
    }
}
