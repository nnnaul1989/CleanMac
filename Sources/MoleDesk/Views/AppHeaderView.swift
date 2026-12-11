import SwiftUI
import AppKit
import MoleCore

struct AppHeaderView: View {
    @EnvironmentObject var model: MoleModel
    var body: some View {
        HStack { VStack(alignment:.leading,spacing:4){Text(model.selected.id == "uninstall" ? "Gỡ ứng dụng" : "Bảng điều khiển").font(.title3.bold());Text(model.selected.id == "uninstall" ? "Quản lý ứng dụng bằng Mole" : "Các công cụ Mole trên máy Mac của bạn").font(.caption).foregroundStyle(.secondary)};Spacer();if model.selected.id != "uninstall" { Image(systemName:"magnifyingglass").foregroundStyle(.secondary);TextField("Tìm công cụ",text:$model.query).textFieldStyle(.plain).frame(width:130) } }.overlay(alignment:.bottom){Rectangle().fill(BoardTheme.border.opacity(0.45)).frame(height:1).offset(y:22)}
    }
}
