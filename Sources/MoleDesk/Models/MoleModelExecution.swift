import SwiftUI
import AppKit
import MoleCore

@MainActor extension MoleModel {
    func run() {
        guard !running, let molePath else { return }
        if selected.id == "uninstall" && appNames.trimmingCharacters(in: .whitespaces).isEmpty { loadInstalledApps(); return }
        if selected.id == "uninstall" && !preview && appNames.trimmingCharacters(in: .whitespaces).isEmpty {
            output = "Nhập tên ứng dụng ở ô phía trên để gỡ ứng dụng cụ thể.\nDùng chế độ chạy thử để xem danh sách ứng dụng đã cài.\n"; statusLine = "Cần tên ứng dụng"; return
        }
        let args = command(for: selected)
        if !preview && selected.destructive {
            let alert = NSAlert(); alert.messageText = "Xác nhận thao tác"; alert.informativeText = "Mole sẽ chạy: mo \(args.joined(separator: " "))\n\nThao tác này có thể thay đổi hoặc xóa dữ liệu."; alert.addButton(withTitle: "Tiếp tục"); alert.addButton(withTitle: "Hủy")
            guard alert.runModal() == .alertFirstButtonReturn else { return }
        }
        startProcess(executable: molePath, arguments: args, label: "mo \(args.joined(separator: " "))", purpose: selected.id == "uninstall" ? (preview ? "uninstallPreview" : "uninstall") : "")
    }
    func loadInstalledApps() {
        guard !running, let molePath else { return }
        appListLoading = true
        startProcess(executable: molePath, arguments: ["uninstall", "--list"], label: "Đang tải danh sách ứng dụng", purpose: "appList")
    }
    func uninstall(_ app: InstalledApp) {
        appNames = app.uninstallName
        run()
    }
    func confirmUninstall(_ app: InstalledApp) {
        let alert = NSAlert(); alert.messageText = "Gỡ \(app.name)?"; alert.informativeText = "Mole sẽ gỡ ứng dụng và các tệp liên quan. Ứng dụng sẽ chuyển các mục đã gỡ vào Thùng rác nếu Mole hỗ trợ."; alert.addButton(withTitle: "Gỡ ứng dụng"); alert.addButton(withTitle: "Hủy")
        guard alert.runModal() == .alertFirstButtonReturn, let molePath else { return }
        appNames = app.uninstallName
        startProcess(executable: molePath, arguments: ["uninstall", app.uninstallName], label: "mo uninstall \(app.uninstallName)", purpose: "uninstall")
    }
    func refreshMolePath() {
        let home = FileManager.default.homeDirectoryForCurrentUser.path
        let candidates = ["/opt/homebrew/bin/mo", "/usr/local/bin/mo", "\(home)/.local/bin/mo", "\(home)/homebrew/bin/mo"]
        molePath = candidates.first { FileManager.default.isExecutableFile(atPath: $0) }
        if molePath == nil, let path = ProcessInfo.processInfo.environment["PATH"] {
            molePath = path.split(separator: ":").map { "\($0)/mo" }.first { FileManager.default.isExecutableFile(atPath: $0) }
        }
    }
    func installMole() {
        guard !running, !installingMole else { return }
        let alert = NSAlert(); alert.messageText = "Cài đặt Mole?"; alert.informativeText = "Mole Desk sẽ tải Mole từ kho chính thức tw93/Mole. Nếu Homebrew có sẵn, ứng dụng sẽ dùng Homebrew; nếu chưa có, Mole sẽ được cài vào ~/.local/bin, không cần cài Homebrew."; alert.addButton(withTitle: "Cài Mole"); alert.addButton(withTitle: "Hủy")
        guard alert.runModal() == .alertFirstButtonReturn else { return }
        installingMole = true; running = true; startedAt = Date(); exitCode = nil
        let brew = ["/opt/homebrew/bin/brew", "/usr/local/bin/brew"].first { FileManager.default.isExecutableFile(atPath: $0) }
        if let brew {
            startProcess(executable: brew, arguments: ["install", "mole"], label: "brew install mole", isInstall: true)
        } else {
            output = "Đang tải trình cài đặt từ github.com/tw93/Mole…\n"
            statusLine = "Đang tải Mole…"
            Task { @MainActor in
                do {
                    let url = URL(string: "https://raw.githubusercontent.com/tw93/Mole/main/install.sh")!
                    let (data, response) = try await URLSession.shared.data(from: url)
                    guard (response as? HTTPURLResponse)?.statusCode == 200, !data.isEmpty else { throw URLError(.badServerResponse) }
                    let script = FileManager.default.temporaryDirectory.appendingPathComponent("moledesk-mole-install-\(UUID().uuidString).sh")
                    try data.write(to: script, options: .atomic)
                    let prefix = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent(".local/bin").path
                    self.startProcess(executable: "/bin/bash", arguments: [script.path, "--prefix", prefix], label: "Mole installer (official GitHub script)", isInstall: true, cleanup: script)
                } catch {
                    self.running = false; self.installingMole = false; self.statusLine = "Không tải được Mole"
                    self.output += "\nLỗi tải trình cài đặt chính thức: \(error.localizedDescription)\n"
                }
            }
        }
    }
    private func startProcess(executable: String, arguments: [String], label: String, isInstall: Bool = false, cleanup: URL? = nil, purpose: String = "") {
        output = "$ \(label)\n\n"; activity = []; folders = []; infoItems = []; progressComplete = false; detailsExpanded = false
        activePurpose = purpose
        currentStep = isInstall ? "Đang chuẩn bị cài Mole" : initialStep(for: selected)
        statusLine = isInstall ? "Đang cài Mole…" : "Đang chạy…"; exitCode = nil; running = true; startedAt = Date()
        let p = Process(), out = Pipe()
        let needsTerminal = purpose == "uninstall"
        let launchExecutable = needsTerminal ? "/usr/bin/script" : executable
        let launchArguments = needsTerminal ? ["-q", "/dev/null", executable] + arguments : arguments
        p.executableURL = URL(fileURLWithPath: launchExecutable); p.arguments = launchArguments; p.standardOutput = out; p.standardError = out
        if needsTerminal {
            let input = Pipe()
            p.standardInput = input
            inputPipe = input
            uninstallConfirmationSent = false
        } else {
            inputPipe = nil
        }
        p.environment = processEnvironment()
        let source = DispatchSource.makeReadSource(fileDescriptor: out.fileHandleForReading.fileDescriptor, queue: .global(qos: .userInitiated))
        source.setEventHandler { [weak self] in
            let data = out.fileHandleForReading.availableData
            guard !data.isEmpty else { return }
            let chunk = String(decoding: data, as: UTF8.self)
            Task { @MainActor in self?.receive(chunk) }
        }
        source.resume(); reader = source; pipe = out; process = p
        p.terminationHandler = { [weak self] proc in
            source.cancel()
            let remainder = out.fileHandleForReading.readDataToEndOfFile()
            let tail = String(decoding: remainder, as: UTF8.self)
            Task { @MainActor in
                guard let self else { return }; self.receive(tail)
                self.exitCode = proc.terminationStatus; self.running = false
                self.inputPipe = nil
                self.progressComplete = proc.terminationStatus == 0
                let elapsed = self.startedAt.map { Int(Date().timeIntervalSince($0)) } ?? 0
                if let cleanup { try? FileManager.default.removeItem(at: cleanup) }
                if isInstall {
                    self.installingMole = false; self.refreshMolePath()
                    self.statusLine = proc.terminationStatus == 0 && self.molePath != nil ? "Mole đã cài · \(elapsed) giây" : "Cài Mole thất bại · mã \(proc.terminationStatus)"
                    if self.molePath != nil { self.output += "\nĐã tìm thấy Mole tại \(self.molePath!)\n" }
                } else {
                    self.statusLine = proc.terminationStatus == 0 ? "Hoàn tất · \(elapsed) giây" : "Kết thúc với lỗi · mã \(proc.terminationStatus)"
                    if proc.terminationStatus == 0 { self.currentStep = "Đã hoàn tất" }
                    else { self.currentStep = "Tác vụ chưa hoàn tất" }
                    if purpose == "appList" { self.readInstalledApps(); self.appListLoading = false; self.currentStep = "Đã tải \(self.installedApps.count) ứng dụng" }
                    if purpose == "uninstallPreview" { self.currentStep = "Đã tạo bản xem trước · kiểm tra Chi tiết kỹ thuật"; self.detailsExpanded = true; if let app = self.installedApps.first(where: { $0.uninstallName == self.appNames }) { self.previewedAppIDs.insert(app.id) } }
                    if purpose == "uninstall", proc.terminationStatus == 0 { self.installedApps.removeAll { $0.uninstallName == self.appNames }; self.appNames = ""; self.previewedAppIDs = Set(self.previewedAppIDs.filter { id in self.installedApps.contains(where: { $0.id == id }) }) }
                    if ["analyze", "status", "history"].contains(self.selected.id) { self.readStructuredResults() }
                }
            }
        }
        do { try p.run() } catch { running = false; statusLine = "Không thể chạy Mole"; output += "\nLỗi: \(error.localizedDescription)\n" }
    }
    private func initialStep(for action: MoleAction) -> String {
        switch action.id {
        case "clean": return "Đang kiểm tra dữ liệu có thể dọn"
        case "uninstall": return "Đang tìm ứng dụng"
        case "optimize": return "Đang kiểm tra hệ thống"
        case "analyze": return "Đang phân tích dung lượng"
        case "status": return "Đang lấy thông tin máy Mac"
        case "history": return "Đang tải lịch sử hoạt động"
        case "purge": return "Đang quét dự án"
        case "installer": return "Đang tìm bộ cài"
        case "slim": return "Đang kiểm tra ứng dụng"
        default: return "Đang thực hiện tác vụ"
        }
    }

    private func processEnvironment() -> [String: String] {
        var environment = ProcessInfo.processInfo.environment
        let home = FileManager.default.homeDirectoryForCurrentUser.path
        let preferredPaths = [
            "/opt/homebrew/bin",
            "/opt/homebrew/sbin",
            "/usr/local/bin",
            "/usr/local/sbin",
            "\(home)/.local/bin",
            "\(home)/homebrew/bin",
            "\(home)/.linuxbrew/bin"
        ]
        let inheritedPaths = (environment["PATH"] ?? "/usr/bin:/bin:/usr/sbin:/sbin")
            .split(separator: ":")
            .map(String.init)
        var seen = Set<String>()
        let path = (preferredPaths + inheritedPaths)
            .filter { !$0.isEmpty && seen.insert($0).inserted }
            .joined(separator: ":")
        environment["PATH"] = path
        environment["TERM"] = "dumb"
        environment["NO_COLOR"] = "1"
        return environment
    }

    func stop() { process?.terminate(); statusLine = "Đang dừng…" }
}
