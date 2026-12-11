import SwiftUI
import AppKit
import MoleCore

struct DashboardView: View {
    @EnvironmentObject var model: MoleModel
    private let columns = [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)]
    var body: some View {
        VStack(alignment:.leading,spacing:22) {
            HStack(spacing:13) {
                Image(systemName:model.selected.icon).font(.system(size:25,weight:.semibold)).foregroundStyle(BoardTheme.canvas).frame(width:52,height:52).background(BoardTheme.accent.gradient,in:RoundedRectangle(cornerRadius:15)).overlay(RoundedRectangle(cornerRadius:15).stroke(.white.opacity(0.24),lineWidth:1))
                VStack(alignment:.leading,spacing:4){Text(model.selected.title).font(.title2.bold());Text(model.selected.subtitle).foregroundStyle(.secondary)}
                Spacer()
                if model.running { Button("Dừng") { model.stop() }.buttonStyle(.bordered) }
                Button { model.run() } label:{Label(model.running ? "Đang chạy" : "Chạy",systemImage:model.running ? "hourglass" : "play.fill").frame(minWidth:84)}.buttonStyle(.borderedProminent).disabled(model.running || model.molePath == nil)
            }
            RunSettingsView()
            HStack { Text("CÔNG CỤ").font(.caption.bold()).tracking(1.2).foregroundStyle(.secondary);Spacer();Text("\(model.filtered.count) lệnh").font(.caption).foregroundStyle(.tertiary) }
            LazyVGrid(columns:columns,spacing:14) {
                ForEach(model.filtered) { item in
                    Button { model.choose(item) } label:{
                        HStack(alignment:.top,spacing:12){Image(systemName:item.icon).font(.system(size:16,weight:.semibold)).foregroundStyle(item.id == model.selected.id ? BoardTheme.accent : BoardTheme.cyan).frame(width:36,height:36).background(BoardTheme.canvas.opacity(0.68),in:RoundedRectangle(cornerRadius:9)).overlay(RoundedRectangle(cornerRadius:9).stroke(BoardTheme.trace.opacity(0.45),lineWidth:1));VStack(alignment:.leading,spacing:5){Text(item.title).font(.system(size:14,weight:.semibold)).foregroundStyle(.primary);Text(item.subtitle).font(.system(size:11)).foregroundStyle(.secondary).lineLimit(2)};Spacer(minLength:0);Circle().fill(item.id == model.selected.id ? BoardTheme.accent : BoardTheme.trace.opacity(0.75)).frame(width:6,height:6).shadow(color:BoardTheme.accent.opacity(item.id == model.selected.id ? 0.65 : 0),radius:5)}
                            .frame(maxWidth:.infinity,minHeight:58,alignment:.leading).padding(14).background(item.id == model.selected.id ? BoardTheme.accent.opacity(0.08) : BoardTheme.panel,in:RoundedRectangle(cornerRadius:12)).overlay(RoundedRectangle(cornerRadius:12).stroke(item.id == model.selected.id ? BoardTheme.accent.opacity(0.55) : BoardTheme.border.opacity(0.72),lineWidth:1)).shadow(color:.black.opacity(0.18),radius:8,y:4)
                    }.buttonStyle(.plain)
                }
            }
            OutputPanel()
        }
    }
}
