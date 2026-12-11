import Foundation
import AppKit
import MoleCore

@MainActor extension MoleModel {
    func receive(_ chunk: String) {
        output += chunk
        if activePurpose == "uninstall", !uninstallConfirmationSent,
           stripTerminalCodes(output).contains("Enter confirm, ESC cancel:") {
            // The app already obtained explicit confirmation for this exact app.
            // Answer Mole's matching terminal confirmation through the PTY.
            try? inputPipe?.fileHandleForWriting.write(contentsOf: Data([0x0A]))
            uninstallConfirmationSent = true
        }
        for rawLine in chunk.components(separatedBy: .newlines) {
            let line = stripTerminalCodes(rawLine).trimmingCharacters(in: .whitespacesAndNewlines)
            guard !line.isEmpty else { continue }
            collectDirectoryLinks(from: line)
            guard !["analyze", "status", "history"].contains(selected.id), !line.hasPrefix("{") else { continue }
            addActivity(for: line)
        }
    }
    private func stripTerminalCodes(_ value: String) -> String {
        guard let regex = try? NSRegularExpression(pattern: "\\u001B\\[[0-?]*[ -/]*[@-~]") else { return value }
        let range = NSRange(value.startIndex..., in: value)
        return regex.stringByReplacingMatches(in: value, range: range, withTemplate: "")
    }
    private func addActivity(for line: String) {
        let lower = line.lowercased()
        if lower.contains("scan") || lower.contains("search") || lower.contains("find") { currentStep = "Đang quét và tìm dữ liệu…" }
        else if lower.contains("remov") || lower.contains("clean") || lower.contains("delet") { currentStep = "Đang dọn dữ liệu…" }
        else if lower.contains("optim") || lower.contains("refresh") || lower.contains("repair") { currentStep = "Đang tối ưu hệ thống…" }
        else if lower.contains("complete") || lower.contains("finished") || lower.contains("done") { currentStep = "Đang tổng hợp kết quả…" }
        else if lower.contains("install") || lower.contains("download") { currentStep = "Đang tải và cài đặt…" }
        let tone: EventTone = (line.contains("✓") || lower.contains("success") || lower.contains("complete")) ? .success : ((lower.contains("error") || lower.contains("warning") || lower.contains("skip")) ? .warning : .normal)
        let icon = tone == .success ? "checkmark.circle.fill" : (tone == .warning ? "exclamationmark.circle.fill" : "circle.fill")
        var message = line.replacingOccurrences(of: "✓", with: "").replacingOccurrences(of: "✗", with: "").trimmingCharacters(in: .whitespaces)
        if line.hasPrefix("✓") || line.hasPrefix("✔") { message = "Hoàn tất · " + message }
        else if lower.contains("warning") || lower.contains("error") { message = "Cần chú ý · " + message }
        if message.count > 180 { message = String(message.prefix(177)) + "…" }
        activity.append(ActivityEvent(message: message, icon: icon, tone: tone))
        if activity.count > 60 { activity.removeFirst(activity.count - 60) }
    }
    private func collectDirectoryLinks(from line: String) {
        guard line.contains("/") else { return }
        for token in line.split(whereSeparator: { $0.isWhitespace }) {
            var candidate = String(token).trimmingCharacters(in: CharacterSet(charactersIn: "\"'()[]{}<>,;:!"))
            if candidate.hasPrefix("~/") { candidate = (candidate as NSString).expandingTildeInPath }
            guard candidate.hasPrefix("/"), candidate.count > 1 else { continue }
            var isDirectory: ObjCBool = false
            guard FileManager.default.fileExists(atPath: candidate, isDirectory: &isDirectory), isDirectory.boolValue,
                  !folders.contains(where: { $0.path == candidate }) else { continue }
            folders.append(FolderItem(name: URL(fileURLWithPath: candidate).lastPathComponent, path: candidate, size: 0))
        }
    }
    func readStructuredResults() {
        guard let root = jsonCandidates().compactMap({ try? JSONSerialization.jsonObject(with: $0, options: [.fragmentsAllowed]) }).first else { return }
        if selected.id == "analyze", let object = root as? [String: Any] {
            if let entries = object["entries"] as? [[String: Any]] {
                folders = entries.compactMap { entry in
                    guard let path = entry["path"] as? String, (entry["is_dir"] as? Bool) == true else { return nil }
                    let size = (entry["size"] as? NSNumber)?.int64Value ?? 0
                    return FolderItem(name: entry["name"] as? String ?? URL(fileURLWithPath: path).lastPathComponent, path: path, size: size)
                }.sorted { $0.size > $1.size }
            }
            let count = (object["total_files"] as? NSNumber)?.intValue ?? folders.count
            let size = (object["total_size"] as? NSNumber)?.int64Value ?? 0
            infoItems = [InfoItem(key: "Đã quét", value: "\(count) mục"), InfoItem(key: "Dung lượng đã đo", value: ByteCountFormatter.string(fromByteCount: size, countStyle: .file))]
            currentStep = "Đã phân tích \(count) mục"
            return
        }
        var flattened: [InfoItem] = []
        func flatten(_ value: Any, key: String, depth: Int) {
            guard flattened.count < 18, depth < 4 else { return }
            if let dictionary = value as? [String: Any] {
                for child in dictionary.keys.sorted() { flatten(dictionary[child]!, key: key.isEmpty ? child : "\(key) · \(child)", depth: depth + 1) }
            } else if let array = value as? [Any] {
                if !array.isEmpty { flatten(array[0], key: key.isEmpty ? "Mục gần đây" : key, depth: depth + 1) }
            } else {
                let label = key.replacingOccurrences(of: "_", with: " ").capitalized
                let text: String
                if let boolean = value as? Bool { text = boolean ? "Có" : "Không" }
                else if let string = value as? String { text = string }
                else { text = String(describing: value) }
                flattened.append(InfoItem(key: label, value: text))
            }
        }
        flatten(root, key: "", depth: 0)
        infoItems = flattened
    }
    func readInstalledApps() {
        guard let result = jsonCandidates().compactMap({ try? JSONDecoder().decode([InstalledApp].self, from: $0) }).first else {
            installedApps = []
            if exitCode == 0 { statusLine = "Không đọc được danh sách ứng dụng" }
            return
        }
        installedApps = result.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }
    private func jsonCandidates() -> [Data] {
        let chars = Array(output)
        var candidates: [Data] = []
        for start in chars.indices where chars[start] == "{" || chars[start] == "[" {
            var stack: [Character] = []
            var inString = false
            var escaped = false
            for end in start..<chars.count {
                let char = chars[end]
                if inString {
                    if escaped { escaped = false }
                    else if char == "\\" { escaped = true }
                    else if char == "\"" { inString = false }
                    continue
                }
                if char == "\"" { inString = true; continue }
                if char == "{" || char == "[" { stack.append(char); continue }
                if char == "}" || char == "]" {
                    guard let last = stack.last, (last == "{" && char == "}" || last == "[" && char == "]") else { break }
                    stack.removeLast()
                    if stack.isEmpty {
                        let value = String(chars[start...end])
                        if let data = value.data(using: .utf8) { candidates.append(data) }
                        break
                    }
                }
            }
        }
        return candidates
    }
}
