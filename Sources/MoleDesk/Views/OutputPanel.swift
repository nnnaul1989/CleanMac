import SwiftUI
import AppKit
import MoleCore

struct OutputPanel: View {
    @EnvironmentObject var model: MoleModel
    var body: some View {
        VStack(alignment:.leading, spacing:14) {
            HStack(spacing:9) {
                Image(systemName:model.running ? "gearshape.2.fill" : (model.progressComplete ? "checkmark.circle.fill" : "waveform.path")).foregroundStyle(model.running ? BoardTheme.accent : (model.progressComplete ? .green : .secondary))
                Text("TIẾN TRÌNH").font(.caption.bold()).tracking(1)
                Spacer()
                if model.running { Button("Dừng tác vụ") { model.stop() }.buttonStyle(.bordered).controlSize(.small) }
                Text(model.statusLine).font(.caption).foregroundStyle(.secondary)
            }
            VStack(alignment:.leading, spacing:8) {
                HStack { Text(model.currentStep).font(.system(size:13,weight:.semibold)); Spacer(); if model.running { Text("Đang xử lý").font(.caption).foregroundStyle(.secondary) } }
                if model.running { ProgressView().progressViewStyle(.linear).tint(BoardTheme.accent) }
                else { ProgressView(value:model.progressComplete ? 1 : 0).progressViewStyle(.linear).tint(model.progressComplete ? .green : .secondary) }
            }.padding(14).background(BoardTheme.accent.opacity(0.06),in:RoundedRectangle(cornerRadius:10))

            if model.selected.id != "uninstall" {
                if !model.infoItems.isEmpty {
                    LazyVGrid(columns:[GridItem(.adaptive(minimum:145),alignment:.leading)],alignment:.leading,spacing:10) {
                        ForEach(model.infoItems) { item in VStack(alignment:.leading,spacing:4){Text(item.key).font(.caption).foregroundStyle(.secondary);Text(item.value).font(.system(size:13,weight:.semibold)).lineLimit(2).textSelection(.enabled)}.frame(maxWidth:.infinity,alignment:.leading).padding(11).background(BoardTheme.raised,in:RoundedRectangle(cornerRadius:9)) }
                    }
                }

                if !model.activity.isEmpty {
                    VStack(alignment:.leading,spacing:9) {
                        Text("CÁC BƯỚC ĐÃ GHI NHẬN").font(.caption2.bold()).tracking(0.8).foregroundStyle(.secondary)
                        ForEach(model.activity.suffix(7)) { item in
                            HStack(alignment:.top,spacing:9) { Image(systemName:item.icon).foregroundStyle(item.tone == .success ? .green : (item.tone == .warning ? .orange : .secondary)).frame(width:15);Text(item.message).font(.system(size:12)).textSelection(.enabled).frame(maxWidth:.infinity,alignment:.leading) }
                        }
                    }
                } else if model.activity.isEmpty && model.infoItems.isEmpty && !model.running {
                    Text("Tiến trình và kết quả sẽ xuất hiện ở đây.").font(.system(size:12)).foregroundStyle(.secondary).padding(.vertical,3)
                }

                if !model.folders.isEmpty {
                    VStack(alignment:.leading,spacing:8) {
                        Text(model.selected.id == "analyze" ? "THƯ MỤC ĐƯỢC TÌM THẤY" : "THƯ MỤC LIÊN QUAN").font(.caption2.bold()).tracking(0.8).foregroundStyle(.secondary)
                        ScrollView(.vertical) {
                            LazyVStack(spacing:8) {
                                ForEach(model.folders) { folder in
                                    HStack(spacing:8) {
                                        Image(systemName:"folder.fill").foregroundStyle(.orange)
                                        VStack(alignment:.leading,spacing:2){Text(folder.name).font(.system(size:12,weight:.medium));Text(folder.path).font(.system(size:10,design:.monospaced)).foregroundStyle(.secondary).lineLimit(1).truncationMode(.middle)}
                                        Spacer()
                                        if folder.size > 0 { Text(ByteCountFormatter.string(fromByteCount:folder.size,countStyle:.file)).font(.caption).foregroundStyle(.secondary) }
                                        Button { NSWorkspace.shared.activateFileViewerSelecting([URL(fileURLWithPath:folder.path)]) } label:{Label("Mở",systemImage:"arrow.up.right.square").labelStyle(.iconOnly)}.buttonStyle(.bordered).controlSize(.small).help("Mở thư mục trong Finder")
                                    }.padding(9).background(BoardTheme.raised,in:RoundedRectangle(cornerRadius:8))
                                }
                            }
                            .padding(.trailing,3)
                        }
                        .frame(height:min(CGFloat(model.folders.count) * 68, 340))
                        .scrollIndicators(.visible)
                    }
                }
            }

            VStack(alignment:.leading,spacing:8) {
                Button {
                    withAnimation(.easeInOut(duration:0.18)) { model.detailsExpanded.toggle() }
                } label: {
                    HStack(spacing:7) {
                        Image(systemName:model.detailsExpanded ? "chevron.down" : "chevron.right")
                            .font(.system(size:10,weight:.semibold))
                        Text("Chi tiết kỹ thuật")
                            .font(.system(size:12,weight:.medium))
                        Spacer(minLength:0)
                    }
                    .frame(maxWidth:.infinity,alignment:.leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityValue(model.detailsExpanded ? "Đang mở" : "Đang đóng")

                if model.detailsExpanded {
                ScrollView { Text(model.output).font(.system(size:10,design:.monospaced)).foregroundStyle(.secondary).textSelection(.enabled).frame(maxWidth:.infinity,alignment:.leading).padding(10) }.frame(maxHeight:180).background(BoardTheme.raised,in:RoundedRectangle(cornerRadius:8))
                HStack { Spacer();Button { NSPasteboard.general.clearContents();NSPasteboard.general.setString(model.output,forType:.string) } label:{Label("Sao chép chi tiết",systemImage:"doc.on.doc")}.buttonStyle(.bordered).controlSize(.small) }
                }
            }
        }.padding(15).background(BoardTheme.panel,in:RoundedRectangle(cornerRadius:12)).overlay(RoundedRectangle(cornerRadius:12).stroke(BoardTheme.border.opacity(0.5),lineWidth:1))
    }
}
