# RemoteGTV Architecture

RemoteGTV is a native macOS SwiftUI application organized into three modules under `Sources/RemoteGTV/`: **UI**, **Network**, and **Core**. It implements the **Android TV Remote Protocol v2** without external Swift package dependencies.

## Module Overview

### `UI/`
- **`RemoteTVApp.swift`**: Application entry point (`@main`) and `AppDelegate`. Configures a borderless, transparent-titlebar `196×330` window (`WindowConfigurator`) that can be dragged from any background area and quits when the window is closed (`applicationShouldTerminateAfterLastWindowClosed`).
- **`ContentView.swift`**: Main remote shell containing `HeaderView`, `DirectionalPad`, `PlaybackControls`, floating `DeviceListOverlay` / `PairingView` overlays, `LogView` popover, and a local `NSEvent` keyboard monitor.
- **`Theme.swift`**: Centralized colors, gradients, shadows, and animations for the anodized aluminum chassis and tactile buttons.
- **`Components/`**:
  - `DirectionalPad.swift`: Circular clickpad dish with Up, Down, Left, Right, and Center (`OK`) buttons.
  - `PlaybackControls.swift`: 2×3 functional button grid (`Home`, `Play/Pause`, `Back`, `Vol -`, `Mute`, `Vol +`).
  - `PowerButton.swift`: Compact circular red power button in the top bar.
  - `NeumorphicButton.swift`: `TactileButtonStyle` providing press/hover scaling and external keyboard-flash feedback.
  - `DeviceList.swift`: `DeviceListOverlay` displaying discovered mDNS services.

### `Network/`
- **`DiscoveryManager.swift`**: Uses `NWBrowser` to discover devices advertising `_androidtvremote2._tcp` on `local.` via Bonjour/mDNS.
- **`NetworkManager.swift`**: Central connection coordinator (`ObservableObject` singleton). Manages:
  - Auto-reconnect to the last saved device IP (`UserDefaults` key `lastConnectedDeviceIP`).
  - Dual-port TLS connection lifecycle (port `6466` for remote control, port `6467` for pairing).
  - Exponential backoff retries and macOS sleep/wake observers (`NSWorkspace.willSleepNotification` / `didWakeNotification`).
- **`CertUtils.swift`**: Loads or generates a self-signed RSA client identity (`AndroidTVRemoteIdentity_V2`) via OpenSSL and imports it as a `SecIdentity` (stored in Keychain / `Application Support/identity.p12`).
- **`CryptoUtils.swift`**: Computes SHA-256 digests (`CryptoKit`) used to verify the 6-character hex pairing challenge.
- **`ProtocolBuffer.swift`**: Low-level Protocol Buffers varint and wire-type encoder/decoder.
- **`RemoteProtocol.swift`** & **`RemoteMote.proto`**: Message definitions and binary serializers/parsers for pairing (`PairingRequest`, `Options`, `Configuration`, `PairingSecret`) and remote control (`RemoteConfigure`, `RemoteKeyInject`, `PingRequest`, `Keycode`, `Direction`, voice messages).

### `Core/`
- **`Logger.swift`**: In-memory structured log buffer (`OSLogType` levels, categories, timestamp formatting, and text export for the UI popover).
- **`VoiceInputManager.swift`**: Captures microphone input via `AVAudioEngine` and formats it as 8000 Hz, 16-bit, mono PCM chunks (`~200ms` / 3200-byte buffers). Note: Voice session handling (`startVoiceSearch()`, Tag 30 `RemoteVoiceBegin`) is present in `NetworkManager` and `VoiceInputManager`, though no microphone button is currently exposed in the compact UI layout.

## Connection & Pairing Flow

```
Launch
  │
  ├── Saved IP in UserDefaults? ──(yes)──▶ Connect TLS to <ip>:6466 (Control)
  │                                            │
  │                                   Cert rejected / not paired?
  │                                            │
  └──(no)──▶ Show DeviceListOverlay            ▼
               (mDNS _androidtvremote2._tcp) ──▶ Connect TLS to <ip>:6467 (Pairing)
                                                   │
                                          Exchange PairingRequest / Options / Configuration
                                                   │
                                                   ▼
                                          User enters 6-digit hex code in PairingView
                                                   │
                                                   ▼
                                          Verify SHA-256 PairingSecret ──▶ Reconnect on :6466
```
