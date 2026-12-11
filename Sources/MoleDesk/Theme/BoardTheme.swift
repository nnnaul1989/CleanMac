import SwiftUI

enum BoardTheme {
    static let canvas = Color(hex: 0x08151C)
    static let sidebar = Color(hex: 0x0B1B23)
    static let panel = Color(hex: 0x10242C)
    static let raised = Color(hex: 0x142B34)
    static let border = Color(hex: 0x24434B)
    static let trace = Color(hex: 0x2E857B)
    static let accent = Color(hex: 0x6DE7B7)
    static let cyan = Color(hex: 0x58CCD8)
    static let text = Color(hex: 0xE7F4EF)
    static let muted = Color(hex: 0xA1B8B8)
}

extension Color {
    init(hex: UInt) {
        self.init(.sRGB, red: Double((hex >> 16) & 0xFF) / 255, green: Double((hex >> 8) & 0xFF) / 255, blue: Double(hex & 0xFF) / 255, opacity: 1)
    }
}
