# RemoteGTV

<p align="center">
  <img src="Sources/RemoteGTV/AppIcon.png" width="128" height="128" alt="RemoteGTV Icon">
</p>

**RemoteGTV** is a native macOS application designed to control **Android TV** and **Google TV** devices directly from your desktop. Styled after a compact anodized-aluminum remote (`196×330`), it uses SwiftUI and native Apple frameworks with zero external dependencies.

---

## Features

- **Native macOS Experience**: Compact borderless SwiftUI window (`196×330`) with full-window background dragging and automatic quit on close.
- **Auto-Discovery**: Finds Android TV / Google TV devices on your local network via Bonjour / mDNS (`_androidtvremote2._tcp`).
- **Secure TLS Pairing**: Implements the Android TV Remote Protocol v2 pairing handshake on port `6467` using a self-signed RSA client certificate and 6-digit code verification, then switches to the control channel on port `6466`.
- **Full Remote Controls**: Circular D-Pad (`Up`, `Down`, `Left`, `Right`, `OK`), 2×3 functional grid (`Home`, `Play/Pause`, `Back`, `Vol -`, `Mute`, `Vol +`), and a top-bar `Power` button.
- **Keyboard Shortcuts**: Control your TV directly from your Mac keyboard with visual button-press feedback.
- **Instant Reconnect & Sleep/Wake**: Remembers the last connected TV IP, reconnects with backoff, and handles macOS sleep/wake transitions.
- **Built-in System Logs**: Click the ladybug icon in the header to inspect, copy, or clear live connection and protocol logs.
- **Voice & Text Input Status**:
  - *Voice*: Audio capture (`VoiceInputManager`) and protocol voice session handling exist in `Core/` and `Network/`, though the microphone button is not currently exposed in the compact UI.
  - *Text Input*: Sending typed text directly into TV search/input fields is planned (keyboard shortcuts are active).

## Keyboard Shortcuts

| Mac Key | TV Action |
| :--- | :--- |
| `↑` `↓` `←` `→` | D-Pad Navigation |
| `Enter` (`Return`) | Select / OK |
| `Space` | Play / Pause |
| `Esc` or `Backspace` | Back |
| `H` | Home |
| `P` | Power ON / OFF |
| `F11` | Volume Up |

## Technology Stack

- **Language**: [Swift 5.9+](https://swift.org/)
- **Build System**: Swift Package Manager (`Package.swift`, no external dependencies)
- **UI Framework**: [SwiftUI](https://developer.apple.com/xcode/swiftui/) + `AppKit`
- **Networking**: `Network.framework` (`NWConnection`, `NWBrowser`) for mDNS discovery and raw TCP/TLS sockets
- **Protocol**: Custom binary implementation of the **Android TV Remote Protocol v2** (`ProtocolBuffer.swift`)
- **Security**: `Security` framework, `CryptoKit` (SHA-256), and OpenSSL self-signed certificate generation
- **Audio**: `AVFoundation` (`AVAudioEngine`, 8 kHz 16-bit mono PCM)

## Build & Install

### Prerequisites
- macOS 14.0 (Sonoma) or later
- Swift 5.9+ (Xcode 15+ or Xcode Command Line Tools)

### Building the `.app` Bundle

1. **Clone the repository:**
   ```bash
   git clone https://github.com/geosub-m/RemoteGTV.git
   cd RemoteGTV
   ```

2. **Run the build script:**
   ```bash
   ./build_app.sh
   ```
   This compiles a release binary with `swift build -c release`, generates `AppIcon.icns` from `Sources/RemoteGTV/AppIcon.png`, creates `RemoteGTV.app` with `Info.plist`, and ad-hoc signs the bundle.

3. **Run the App:**
   Double-click `RemoteGTV.app` in the project directory or move it to `/Applications`.

### Running Tests

Run the `XCTest` unit test suite (covering `CryptoUtils`, `ProtocolBuffer`, and `RemoteProtocol`):

```bash
swift test
```

## Project Structure

See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) for a detailed overview of the protocol flow and module responsibilities.

```text
RemoteGTV/
├── Package.swift
├── build_app.sh
├── docs/
│   └── ARCHITECTURE.md
├── Sources/RemoteGTV/
│   ├── AppIcon.png
│   ├── Core/
│   │   ├── Logger.swift
│   │   └── VoiceInputManager.swift
│   ├── Network/
│   │   ├── CertUtils.swift
│   │   ├── CryptoUtils.swift
│   │   ├── DiscoveryManager.swift
│   │   ├── NetworkManager.swift
│   │   ├── ProtocolBuffer.swift
│   │   ├── RemoteMote.proto
│   │   └── RemoteProtocol.swift
│   └── UI/
│       ├── ContentView.swift
│       ├── RemoteTVApp.swift
│       ├── Theme.swift
│       └── Components/
│           ├── DeviceList.swift
│           ├── DirectionalPad.swift
│           ├── NeumorphicButton.swift
│           ├── PlaybackControls.swift
│           └── PowerButton.swift
└── Tests/RemoteGTVTests/
    ├── CryptoUtilsTests.swift
    ├── ProtocolBufferTests.swift
    └── RemoteProtocolTests.swift
```

## Contributing

Contributions are welcome! Please open an issue or submit a pull request using the repository templates.

## License

This project is licensed under the MIT License — see the [LICENSE](LICENSE) file for details.

---
*Disclaimer: "Android TV" and "Google TV" are trademarks of Google LLC. This project is an unofficial client and is not affiliated with Google.*
