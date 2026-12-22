import SwiftUI
import AppKit
import OSLog

struct ContentView: View {
    @StateObject private var network = NetworkManager.shared
    @State private var showLogs: Bool = false
    @State private var activeKey: Keycode? = nil
    @State private var keyMonitor: Any? = nil
    @State private var keyHighlightResetWork: DispatchWorkItem? = nil
    
    var body: some View {
        ZStack {
            // Anodized aluminum remote body
            Theme.Gradients.chassis
                .ignoresSafeArea()
            
            // Subtle machined top-to-bottom inner rim highlight
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .strokeBorder(
                    LinearGradient(
                        colors: [Color.white.opacity(0.10), Color.white.opacity(0.02), Color.black.opacity(0.35)],
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    lineWidth: 1
                )
                .ignoresSafeArea()
                .allowsHitTesting(false)
            
            // Main remote layout (never shifts when overlays appear)
            VStack(spacing: 0) {
                // Unified top bar on the same row as macOS traffic lights + debug + compact power
                HeaderView(
                    showLogs: $showLogs,
                    statusMessage: network.statusMessage,
                    connectionState: network.connectionState,
                    isPowerPressed: activeKey == .power,
                    onStatusTap: {
                        if network.showDevicePicker {
                            network.closeDevicePicker()
                        } else {
                            network.openDevicePicker()
                        }
                    },
                    onPowerTap: {
                        sendRemoteKey(.power)
                    }
                )
                .frame(height: 28)
                .padding(.top, 2)
                
                Spacer(minLength: 10)
                
                // Circular D-Pad
                DirectionalPad(
                    activeKey: activeKey,
                    onKey: { sendRemoteKey($0) }
                )
                
                Spacer(minLength: 12)
                
                // 2x3 Functional Buttons
                PlaybackControls(
                    activeKey: activeKey,
                    onKey: { sendRemoteKey($0) }
                )
                .padding(.bottom, 12)
            }
            .padding(.horizontal, 10)
            .ignoresSafeArea(.container, edges: .top)
            
            // Floating Device Picker Overlay (does not shift remote layout)
            if network.showDevicePicker && !network.isPairing {
                Color.black.opacity(0.45)
                    .ignoresSafeArea()
                    .onTapGesture {
                        if network.hasSavedDevice {
                            network.closeDevicePicker()
                        }
                    }
                    .transition(.opacity)
                
                DeviceListOverlay()
                    .transition(.opacity.combined(with: .scale(scale: 0.94)))
                    .zIndex(2)
            }
            
            // Floating Pairing Prompt Overlay
            if network.isPairing {
                Color.black.opacity(0.55)
                    .ignoresSafeArea()
                    .transition(.opacity)
                
                PairingView()
                    .transition(.opacity.combined(with: .scale(scale: 0.94)))
                    .zIndex(3)
            }
        }
        .frame(width: 196, height: 330)
        .animation(Theme.Animations.overlay, value: network.showDevicePicker)
        .animation(Theme.Animations.overlay, value: network.isPairing)
        .onAppear {
            installKeyboardMonitor()
        }
        .onDisappear {
            removeKeyboardMonitor()
        }
    }
    
    private func sendRemoteKey(_ key: Keycode, flash: Bool = false) {
        network.sendKey(key)
        if flash {
            triggerKeyFlash(key)
        }
    }
    
    private func triggerKeyFlash(_ key: Keycode) {
        keyHighlightResetWork?.cancel()
        activeKey = key
        let work = DispatchWorkItem {
            activeKey = nil
        }
        keyHighlightResetWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.14, execute: work)
    }
    
    private func installKeyboardMonitor() {
        guard keyMonitor == nil else { return }
        keyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
            if network.isPairing { return event }
            
            let mappedKey: Keycode?
            switch event.keyCode {
            case 123: mappedKey = .dpadLeft
            case 124: mappedKey = .dpadRight
            case 125: mappedKey = .dpadDown
            case 126: mappedKey = .dpadUp
            case 36:  mappedKey = .dpadCenter // Enter
            case 49:  mappedKey = .playPause  // Space
            case 53:  mappedKey = .back       // Esc
            case 51:  mappedKey = .back       // Backspace
            case 4:   mappedKey = .home       // H
            case 103: mappedKey = .volumeUp
            case 35:  mappedKey = .power      // P
            default:  mappedKey = nil
            }
            
            if let key = mappedKey {
                sendRemoteKey(key, flash: true)
                return nil
            }
            return event
        }
    }
    
    private func removeKeyboardMonitor() {
        if let monitor = keyMonitor {
            NSEvent.removeMonitor(monitor)
            keyMonitor = nil
        }
        keyHighlightResetWork?.cancel()
        keyHighlightResetWork = nil
    }
}

struct HeaderView: View {
    @Binding var showLogs: Bool
    let statusMessage: String
    let connectionState: NetworkManager.ConnectionState
    let isPowerPressed: Bool
    let onStatusTap: () -> Void
    let onPowerTap: () -> Void
    
    @State private var isPulsing: Bool = false
    @State private var isStatusHovered: Bool = false
    @State private var isBugHovered: Bool = false
    
    private var isConnecting: Bool {
        connectionState == .connecting || connectionState == .searching
    }
    
    var body: some View {
        HStack(spacing: 4) {
            // Clear the red close & yellow minimize traffic light buttons on the left
            Spacer()
                .frame(width: 36)
            
            Button(action: onStatusTap) {
                HStack(spacing: 5) {
                    ZStack {
                        if isConnecting {
                            Circle()
                                .fill(statusColor.opacity(0.45))
                                .frame(width: 10, height: 10)
                                .scaleEffect(isPulsing ? 1.35 : 0.75)
                                .opacity(isPulsing ? 0.0 : 0.75)
                        }
                        Circle()
                            .fill(statusColor)
                            .frame(width: 6, height: 6)
                            .shadow(color: statusColor.opacity(0.65), radius: 2.5, x: 0, y: 0)
                    }
                    .frame(width: 10, height: 10)
                    
                    Text(statusMessage)
                        .font(.system(size: 9.5, weight: .medium, design: .rounded))
                        .foregroundColor(isStatusHovered ? Theme.Colors.textPrimary : Theme.Colors.textSecondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .contentTransition(.opacity)
                }
                .padding(.horizontal, 6.5)
                .padding(.vertical, 3)
                .background(
                    Capsule(style: .continuous)
                        .fill(Color.white.opacity(isStatusHovered ? 0.09 : 0.045))
                )
                .overlay(
                    Capsule(style: .continuous)
                        .strokeBorder(Color.white.opacity(isStatusHovered ? 0.15 : 0.07), lineWidth: 1)
                )
            }
            .buttonStyle(.plain)
            .help("Click to select or switch TV")
            .onHover { inside in
                isStatusHovered = inside
                if inside { NSCursor.pointingHand.push() } else { NSCursor.pop() }
            }
            
            Spacer(minLength: 2)
            
            Button(action: { showLogs = true }) {
                Image(systemName: "ladybug.fill")
                    .font(.system(size: 10.5))
                    .foregroundColor(isBugHovered ? Theme.Colors.textPrimary : Theme.Colors.textSecondary)
                    .frame(width: 20, height: 20)
                    .background(
                        Circle()
                            .fill(Color.white.opacity(isBugHovered ? 0.09 : 0.0))
                    )
            }
            .buttonStyle(.plain)
            .help("System Logs")
            .onHover { inside in
                isBugHovered = inside
                if inside { NSCursor.pointingHand.push() } else { NSCursor.pop() }
            }
            .popover(isPresented: $showLogs, arrowEdge: .bottom) {
                LogView()
                    .frame(width: 400, height: 300)
            }
            
            PowerButton(
                size: 19,
                isExternallyPressed: isPowerPressed,
                action: onPowerTap
            )
        }
        .onChange(of: isConnecting) { _, connecting in
            updatePulse(connecting)
        }
        .onAppear {
            updatePulse(isConnecting)
        }
    }
    
    private func updatePulse(_ active: Bool) {
        if active {
            withAnimation(.easeInOut(duration: 1.1).repeatForever(autoreverses: false)) {
                isPulsing = true
            }
        } else {
            withAnimation(.easeOut(duration: 0.2)) {
                isPulsing = false
            }
        }
    }
    
    private var statusColor: Color {
        switch connectionState {
        case .connected: return Theme.Colors.statusConnected
        case .connecting, .searching: return Theme.Colors.statusConnecting
        case .error(_): return Theme.Colors.statusError
        default: return Theme.Colors.statusDisconnected
        }
    }
}

struct PairingView: View {
    @ObservedObject var network = NetworkManager.shared
    @State private var pairingCode: String = ""
    @FocusState private var isFieldFocused: Bool
    
    var body: some View {
        VStack(spacing: 14) {
            Text("Pairing Required")
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .foregroundColor(Theme.Colors.textPrimary)
            
            TextField("Enter 6-digit code", text: $pairingCode)
                .textFieldStyle(.plain)
                .padding(10)
                .background(
                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                        .fill(Color.black.opacity(0.35))
                        .overlay(
                            RoundedRectangle(cornerRadius: 9, style: .continuous)
                                .strokeBorder(Color.white.opacity(0.12), lineWidth: 1)
                        )
                )
                .foregroundColor(Theme.Colors.textPrimary)
                .font(.system(size: 15, weight: .bold, design: .monospaced))
                .multilineTextAlignment(.center)
                .frame(width: 142)
                .focused($isFieldFocused)
                .onSubmit {
                    network.sendPairingSecret(pairingCode)
                    pairingCode = ""
                }
            
            HStack(spacing: 12) {
                Button("Cancel") {
                    network.isPairing = false
                    network.disconnect()
                }
                .buttonStyle(.plain)
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundColor(Theme.Colors.textPrimary)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(RoundedRectangle(cornerRadius: 8, style: .continuous).fill(Color.red.opacity(0.28)))
                
                Button("Pair Device") {
                    network.sendPairingSecret(pairingCode)
                    pairingCode = ""
                }
                .buttonStyle(.plain)
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .foregroundColor(.white)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(RoundedRectangle(cornerRadius: 8, style: .continuous).fill(Theme.Colors.statusConnected.opacity(0.45)))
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
                .shadow(color: Color.black.opacity(0.65), radius: 16, x: 0, y: 8)
        )
        .padding(.horizontal, 12)
        .onAppear {
            isFieldFocused = true
        }
    }
}

struct LogView: View {
    @ObservedObject var logger = Logger.shared
    
    var body: some View {
        VStack(spacing: 10) {
            HStack {
                Text("System Logs")
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                Spacer()
                Button("Copy") {
                    let pasteboard = NSPasteboard.general
                    pasteboard.clearContents()
                    pasteboard.setString(logger.exportLogs(), forType: .string)
                }
                Button("Clear") { logger.clear() }
            }
            .padding(.horizontal, 4)
            
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 5) {
                    ForEach(logger.logs) { log in
                        HStack(alignment: .top, spacing: 6) {
                            Text(Logger.timeFormatter.string(from: log.date))
                                .font(.caption2.monospaced())
                                .foregroundColor(.gray)
                                .frame(width: 72, alignment: .leading)
                            VStack(alignment: .leading, spacing: 1) {
                                Text("[\(log.category)]")
                                    .font(.caption2)
                                    .fontWeight(.bold)
                                    .foregroundColor(Theme.Colors.accent)
                                Text(log.message)
                                    .font(.caption)
                                    .foregroundColor(color(for: log.type))
                            }
                        }
                    }
                }
                .padding(10)
            }
            .background(Color.black.opacity(0.75))
            .cornerRadius(8)
        }
        .padding(12)
        .background(Theme.Colors.chassisMid)
    }
    
    private func color(for type: OSLogType) -> Color {
        switch type {
        case .error, .fault: return Theme.Colors.statusError
        case .debug: return .gray
        default: return Theme.Colors.textPrimary
        }
    }
}
