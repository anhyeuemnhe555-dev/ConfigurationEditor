import Foundation

enum Templates {
    static func uuid() -> String { UUID().uuidString }

    static var blank: PlistNode { .d("Root", []) }

    /// Khung Configuration Profile (.mobileconfig)
    static var profile: PlistNode {
        .d("Root", [
            .a("PayloadContent", []),
            .s("PayloadDisplayName", "My Profile"),
            .s("PayloadIdentifier", "com.example.profile"),
            .s("PayloadOrganization", "Example"),
            .s("PayloadDescription", ""),
            .s("PayloadType", "Configuration"),
            .s("PayloadUUID", uuid()),
            .i("PayloadVersion", 1),
            .b("PayloadRemovalDisallowed", false)
        ])
    }

    /// Khung tự đặt cho Voice Control. Cần đối chiếu với file xuất thật từ
    /// Cài đặt > Trợ năng > Điều khiển bằng giọng nói > Tuỳ chỉnh lệnh.
    static var voiceCommands: PlistNode {
        .d("Root", [
            .a("Commands", [
                .d("", [
                    .s("Phrase", "Mở ứng dụng ví dụ"),
                    .s("Action", "OpenApp"),
                    .s("Parameter", "com.apple.Preferences"),
                    .b("Enabled", true)
                ])
            ])
        ])
    }

    // MARK: Payload cho .mobileconfig
    static func wifiPayload() -> PlistNode {
        .d("", [
            .s("PayloadType", "com.apple.wifi.managed"),
            .s("PayloadIdentifier", "com.example.profile.wifi"),
            .s("PayloadUUID", uuid()),
            .i("PayloadVersion", 1),
            .s("PayloadDisplayName", "Wi-Fi"),
            .s("SSID_STR", "MyNetwork"),
            .s("EncryptionType", "WPA"),
            .s("Password", ""),
            .b("AutoJoin", true),
            .b("HIDDEN_NETWORK", false)
        ])
    }

    static func webClipPayload() -> PlistNode {
        .d("", [
            .s("PayloadType", "com.apple.webClip.managed"),
            .s("PayloadIdentifier", "com.example.profile.webclip"),
            .s("PayloadUUID", uuid()),
            .i("PayloadVersion", 1),
            .s("PayloadDisplayName", "Web Clip"),
            .s("Label", "Example"),
            .s("URL", "https://example.com"),
            .b("IsRemovable", true),
            .b("FullScreen", false)
        ])
    }
}
