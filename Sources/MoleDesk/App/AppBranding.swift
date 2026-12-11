import AppKit

enum AppBranding {
    static var icon: NSImage {
        if let url = Bundle.main.url(forResource: "AppIcon", withExtension: "png"),
           let image = NSImage(contentsOf: url) {
            return image
        }
        return NSApplication.shared.applicationIconImage
    }

    static func applyToDock() {
        NSApplication.shared.applicationIconImage = icon
    }
}
