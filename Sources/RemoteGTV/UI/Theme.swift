import SwiftUI

enum Theme {
    enum Colors {
        // Anodized dark aluminum chassis
        static let chassisTop = Color(red: 0.145, green: 0.150, blue: 0.172)
        static let chassisMid = Color(red: 0.115, green: 0.119, blue: 0.138)
        static let chassisBottom = Color(red: 0.088, green: 0.091, blue: 0.106)
        
        // Recessed D-pad dish
        static let dishOuter = Color(red: 0.135, green: 0.140, blue: 0.162)
        static let dishInner = Color(red: 0.092, green: 0.095, blue: 0.112)
        
        // Machined keycap surfaces
        static let keyTop = Color(red: 0.185, green: 0.192, blue: 0.220)
        static let keyBottom = Color(red: 0.132, green: 0.137, blue: 0.158)
        static let keyHoverTop = Color(red: 0.225, green: 0.233, blue: 0.266)
        static let keyHoverBottom = Color(red: 0.162, green: 0.168, blue: 0.194)
        static let keyPressedTop = Color(red: 0.100, green: 0.104, blue: 0.122)
        static let keyPressedBottom = Color(red: 0.128, green: 0.133, blue: 0.152)
        
        // Specular chamfer highlights
        static let rimLight = Color.white.opacity(0.14)
        static let rimLightHover = Color.white.opacity(0.24)
        static let rimDark = Color.black.opacity(0.55)
        static let dropShadow = Color.black.opacity(0.42)
        
        // Status indicators (Apple HIG system tones)
        static let statusConnected = Color(red: 0.188, green: 0.820, blue: 0.345)
        static let statusConnecting = Color(red: 1.0, green: 0.839, blue: 0.039)
        static let statusError = Color(red: 1.0, green: 0.271, blue: 0.227)
        static let statusDisconnected = Color(red: 0.557, green: 0.557, blue: 0.576)
        
        // Typography & Accents
        static let textPrimary = Color.white.opacity(0.92)
        static let textSecondary = Color.white.opacity(0.52)
        static let accent = Color(red: 0.25, green: 0.62, blue: 1.0)
        static let darkBase = chassisMid
    }
    
    enum Gradients {
        static let chassis = LinearGradient(
            colors: [Colors.chassisTop, Colors.chassisMid, Colors.chassisBottom],
            startPoint: .top,
            endPoint: .bottom
        )
        
        static let keyNormal = LinearGradient(
            colors: [Colors.keyTop, Colors.keyBottom],
            startPoint: .top,
            endPoint: .bottom
        )
        
        static let keyHover = LinearGradient(
            colors: [Colors.keyHoverTop, Colors.keyHoverBottom],
            startPoint: .top,
            endPoint: .bottom
        )
        
        static let keyPressed = LinearGradient(
            colors: [Colors.keyPressedTop, Colors.keyPressedBottom],
            startPoint: .top,
            endPoint: .bottom
        )
        
        static let chamferRim = LinearGradient(
            colors: [Colors.rimLight, Color.white.opacity(0.03), Colors.rimDark],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        
        static let chamferRimHover = LinearGradient(
            colors: [Colors.rimLightHover, Color.white.opacity(0.06), Colors.rimDark],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    enum Animations {
        static let press = Animation.spring(response: 0.20, dampingFraction: 0.66)
        static let hover = Animation.easeOut(duration: 0.15)
        static let overlay = Animation.spring(response: 0.28, dampingFraction: 0.82)
    }
    
    enum Layout {
        static let cornerRadius: CGFloat = 13
        static let buttonSize: CGFloat = 64
        static let smallButtonSize: CGFloat = 52
    }
}
