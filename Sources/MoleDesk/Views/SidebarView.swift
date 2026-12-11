import SwiftUI
import AppKit
import MoleCore

struct SidebarView: View {
    @EnvironmentObject var model: MoleModel
    @State private var showingFirstLaunchHelp = false
    @State private var showingAbout = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 10) { Image(nsImage:AppBranding.icon).resizable().frame(width:40,height:40).clipShape(RoundedRectangle(cornerRadius:11)).shadow(color:BoardTheme.accent.opacity(0.24),radius:8); VStack(alignment:.leading,spacing:2){Text("Mole Desk").font(.headline);Text("Dọn dẹp Mac").font(.caption).foregroundStyle(.secondary)} }.padding(.horizontal,18).padding(.top,22).padding(.bottom,24)
            Text("MENU").font(.caption2.bold()).tracking(1.1).foregroundStyle(.tertiary).padding(.horizontal,19).padding(.bottom,9)
            ForEach([("sparkles","Tất cả công cụ"),("trash","Dọn dẹp"),("heart.text.square","Kiểm tra"),("wrench.and.screwdriver","Công cụ")],id:\.0) { icon,title in
                Button { model.navigate(to:title) } label: { Label(title,systemImage:icon).font(.system(size:13,weight:.medium)).frame(maxWidth:.infinity,alignment:.leading).padding(.vertical,9).padding(.horizontal,11).background(model.category == title ? BoardTheme.accent.opacity(0.1) : .clear,in:RoundedRectangle(cornerRadius:8)) }.buttonStyle(.plain).padding(.horizontal,10).disabled(model.running)
            }
            Spacer()
            Button { showingFirstLaunchHelp = true } label: {
                Label("Mở app & quyền riêng tư", systemImage: "questionmark.circle")
                    .font(.system(size: 12, weight: .medium))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 8)
                    .padding(.horizontal, 10)
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 10)
            .padding(.bottom, 8)

            if let path = model.molePath {
                HStack(spacing:9){Circle().fill(Color.green).frame(width:8,height:8);VStack(alignment:.leading,spacing:2){Text("Mole đã kết nối").font(.system(size:12,weight:.medium));Text(path).font(.system(size:10,design:.monospaced)).foregroundStyle(.secondary)}}.padding(14).frame(maxWidth:.infinity,alignment:.leading).background(BoardTheme.panel,in:RoundedRectangle(cornerRadius:10)).padding(12)
            } else {
                VStack(alignment:.leading,spacing:8){HStack(spacing:8){Circle().fill(.orange).frame(width:8,height:8);Text("Chưa có Mole").font(.system(size:12,weight:.medium))};Button { model.installMole() } label:{Label(model.installingMole ? "Đang cài…" : "Cài Mole",systemImage:"arrow.down.circle").font(.system(size:12,weight:.semibold)).frame(maxWidth:.infinity)}.buttonStyle(.borderedProminent).disabled(model.running)}.padding(12).frame(maxWidth:.infinity,alignment:.leading).background(BoardTheme.panel,in:RoundedRectangle(cornerRadius:10)).padding(12)
            }
            Button { showingAbout = true } label: {
                VStack(alignment:.leading,spacing:3) {
                    Text("Mole Desk").font(.system(size:10,weight:.semibold)).foregroundStyle(.secondary)
                    Text("Được tạo bởi Nguyen Ngo Luan").font(.system(size:10)).foregroundStyle(.tertiary)
                }
                .frame(maxWidth:.infinity,alignment:.leading)
                .padding(.horizontal,18)
                .padding(.bottom,14)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .help("Thông tin về Mole Desk")
        }.background(BoardTheme.sidebar)
            .overlay(alignment:.trailing) { Rectangle().fill(BoardTheme.border.opacity(0.75)).frame(width:1) }
            .sheet(isPresented: $showingFirstLaunchHelp) { GatekeeperHelpView() }
            .sheet(isPresented: $showingAbout) { AboutView() }
    }
}
