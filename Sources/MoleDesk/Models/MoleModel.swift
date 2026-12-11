import SwiftUI
import AppKit
import MoleCore

@MainActor final class MoleModel: ObservableObject {
    @Published var selected = MoleActionCatalog.all[0]
    @Published var output = "Chọn một công cụ rồi nhấn Chạy để bắt đầu.\n"
    @Published var running = false
    @Published var preview = true
    @Published var query = ""
    @Published var category = "Tất cả công cụ"
    @Published var path = ""
    @Published var appNames = ""
    @Published var statusLine = "Sẵn sàng"
    @Published var exitCode: Int32?
    @Published var molePath: String?
    @Published var installingMole = false
    @Published var activity: [ActivityEvent] = []
    @Published var folders: [FolderItem] = []
    @Published var infoItems: [InfoItem] = []
    @Published var currentStep = "Chọn công cụ để bắt đầu"
    @Published var progressComplete = false
    @Published var detailsExpanded = false
    @Published var installedApps: [InstalledApp] = []
    @Published var appSearch = ""
    @Published var appListLoading = false
    @Published var previewedAppIDs: Set<String> = []
    var process: Process?
    var reader: DispatchSourceRead?
    var pipe: Pipe?
    var inputPipe: Pipe?
    var uninstallConfirmationSent = false
    var startedAt: Date?
    var activePurpose = ""
    init() { refreshMolePath() }
    var filtered: [MoleAction] { MoleActionCatalog.all.filter { action in
        let categoryMatches = category == "Tất cả công cụ" || (category == "Dọn dẹp" && action.group == "DỌN DẸP") || (category == "Kiểm tra" && action.group == "KIỂM TRA") || (category == "Công cụ" && (action.group == "CÔNG CỤ" || action.group == "BẢO TRÌ"))
        return categoryMatches && (query.isEmpty || action.title.localizedCaseInsensitiveContains(query) || action.subtitle.localizedCaseInsensitiveContains(query))
    } }
    var filteredInstalledApps: [InstalledApp] { installedApps.filter { appSearch.isEmpty || $0.name.localizedCaseInsensitiveContains(appSearch) || $0.path.localizedCaseInsensitiveContains(appSearch) } }
    func choose(_ action: MoleAction) {
        selected = action; output = "Sẵn sàng chạy: mo \(command(for: action).joined(separator: " "))\n"; exitCode = nil; activity = []; folders = []; infoItems = []; progressComplete = false; currentStep = "Sẵn sàng bắt đầu"
        if action.id == "uninstall" { loadInstalledApps() }
    }
    func navigate(to category: String) {
        guard !running else { return }
        let wasUninstalling = selected.id == "uninstall"
        self.category = category
        guard wasUninstalling else { return }
        let defaultActionID: String
        switch category {
        case "Dọn dẹp": defaultActionID = "clean"
        case "Kiểm tra": defaultActionID = "analyze"
        case "Công cụ": defaultActionID = "optimize"
        default: defaultActionID = "clean"
        }
        if let action = MoleActionCatalog.all.first(where: { $0.id == defaultActionID }) { choose(action) }
    }
    func command(for action: MoleAction) -> [String] {
        var args = preview ? action.preview : action.live
        if action.id == "uninstall", !appNames.trimmingCharacters(in: .whitespaces).isEmpty {
            args = ["uninstall"] + (preview ? ["--dry-run"] : []) + appNames.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }
        }
        if action.id == "analyze", !path.trimmingCharacters(in: .whitespaces).isEmpty { args += [path] }
        return args
    }
}
