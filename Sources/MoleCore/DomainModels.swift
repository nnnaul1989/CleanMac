import Foundation

public struct MoleAction: Identifiable, Hashable {
    public let id: String
    public let title: String
    public let subtitle: String
    public let icon: String
    public let group: String
    public let preview: [String]
    public let live: [String]
    public var destructive: Bool = false
    public init(id: String, title: String, subtitle: String, icon: String, group: String, preview: [String], live: [String], destructive: Bool = false) {
        self.id = id; self.title = title; self.subtitle = subtitle; self.icon = icon; self.group = group; self.preview = preview; self.live = live; self.destructive = destructive
    }
}

public struct ActivityEvent: Identifiable {
    public let id = UUID()
    public let message: String
    public let icon: String
    public let tone: EventTone
    public init(message: String, icon: String, tone: EventTone) { self.message = message; self.icon = icon; self.tone = tone }
}
public enum EventTone: Equatable { case normal, success, warning }
public struct FolderItem: Identifiable {
    public var id: String { path }
    public let name: String
    public let path: String
    public let size: Int64
    public init(name: String, path: String, size: Int64) { self.name = name; self.path = path; self.size = size }
}
public struct InfoItem: Identifiable {
    public var id: String { key }
    public let key: String
    public let value: String
    public init(key: String, value: String) { self.key = key; self.value = value }
}
public struct InstalledApp: Identifiable, Decodable {
    public var id: String { bundleID + path }
    public let name: String
    public let bundleID: String
    public let source: String
    public let uninstallName: String
    public let path: String
    public let size: String
    enum CodingKeys: String, CodingKey { case name, source, path, size; case bundleID = "bundle_id"; case uninstallName = "uninstall_name" }
}

