import SwiftUI
import AppKit
import MoleCore

struct UninstallScreen: View {
    @EnvironmentObject var model: MoleModel
    var body: some View {
        VStack(alignment:.leading,spacing:18) {
            HStack {
                Button { model.choose(MoleActionCatalog.all[0]) } label:{Label("Tất cả công cụ",systemImage:"arrow.left")}.buttonStyle(.bordered)
                Spacer()
                if model.running { Button("Dừng") { model.stop() }.buttonStyle(.bordered) }
                Button { model.loadInstalledApps() } label:{Label("Tải lại danh sách",systemImage:"arrow.clockwise")}.buttonStyle(.bordered).disabled(model.running || model.molePath == nil)
            }
            HStack(spacing:13) {
                Image(nsImage:AppBranding.icon).resizable().frame(width:60,height:60).clipShape(RoundedRectangle(cornerRadius:15)).overlay(RoundedRectangle(cornerRadius:15).stroke(BoardTheme.accent.opacity(0.5),lineWidth:1)).shadow(color:BoardTheme.accent.opacity(0.18),radius:12)
                VStack(alignment:.leading,spacing:4){Text("Gỡ ứng dụng").font(.title2.bold());Text("Chọn ứng dụng, xem trước mục cần gỡ, rồi xác nhận.").foregroundStyle(.secondary)}
            }
            RunSettingsView()
            InstalledAppsPanel()
            OutputPanel()
        }
    }
}
