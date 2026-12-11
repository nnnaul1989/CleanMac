import SwiftUI
import AppKit
import MoleCore

struct InstalledAppsPanel: View {
    @EnvironmentObject var model: MoleModel
    var body: some View {
        VStack(alignment:.leading,spacing:12) {
            HStack {
                VStack(alignment:.leading,spacing:3){Text("ỨNG DỤNG ĐÃ CÀI").font(.caption.bold()).tracking(0.9);Text("\(model.filteredInstalledApps.count) ứng dụng").font(.caption).foregroundStyle(.secondary)}
                Spacer()
                TextField("Tìm ứng dụng",text:$model.appSearch).textFieldStyle(.roundedBorder).frame(width:175)
                Button { model.loadInstalledApps() } label:{Image(systemName:"arrow.clockwise")}.buttonStyle(.bordered).controlSize(.small).help("Tải lại danh sách")
            }
            if model.appListLoading { ProgressView("Đang tải danh sách từ Mole…").frame(maxWidth:.infinity,alignment:.leading) }
            else if model.installedApps.isEmpty { Text("Chưa có dữ liệu ứng dụng. Nhấn tải lại để thử lần nữa.").font(.system(size:12)).foregroundStyle(.secondary).padding(.vertical,8) }
            else {
                ScrollView(.vertical) {
                    LazyVStack(spacing:8) {
                        ForEach(model.filteredInstalledApps) { app in
                            HStack(spacing:11) {
                                Image(nsImage:NSWorkspace.shared.icon(forFile:app.path)).resizable().frame(width:34,height:34).clipShape(RoundedRectangle(cornerRadius:7))
                                VStack(alignment:.leading,spacing:3){Text(app.name).font(.system(size:13,weight:.semibold));Text(app.path).font(.system(size:10,design:.monospaced)).foregroundStyle(.secondary).lineLimit(1).truncationMode(.middle)}
                                Spacer(minLength:8)
                                Text(app.size).font(.caption).foregroundStyle(.secondary).frame(minWidth:56,alignment:.trailing)
                                Button { NSWorkspace.shared.activateFileViewerSelecting([URL(fileURLWithPath:app.path)]) } label:{Image(systemName:"arrow.up.right.square")}.buttonStyle(.bordered).controlSize(.small).help("Mở vị trí trong Finder")
                                if model.preview && model.previewedAppIDs.contains(app.id) {
                                    Button { model.confirmUninstall(app) } label:{Label("Gỡ thật",systemImage:"trash").labelStyle(.titleAndIcon)}.buttonStyle(.borderedProminent).tint(.red).controlSize(.small).disabled(model.running)
                                } else if model.preview {
                                    Button { model.uninstall(app) } label:{Label("Gỡ",systemImage:"eye")}.buttonStyle(.bordered).controlSize(.small).help("Chạy thử để xem các mục Mole sẽ gỡ").disabled(model.running)
                                } else {
                                    Button { model.uninstall(app) } label:{Label("Gỡ ứng dụng",systemImage:"trash")}.buttonStyle(.borderedProminent).tint(.red).controlSize(.small).disabled(model.running)
                                }
                            }.padding(10).background(BoardTheme.raised,in:RoundedRectangle(cornerRadius:9))
                        }
                    }.padding(.trailing,3)
                }.frame(height:min(CGFloat(max(model.filteredInstalledApps.count,1))*62,360)).scrollIndicators(.visible)
            }
        }.padding(14).background(BoardTheme.panel,in:RoundedRectangle(cornerRadius:12)).overlay(RoundedRectangle(cornerRadius:12).stroke(BoardTheme.border.opacity(0.45),lineWidth:1))
    }
}
