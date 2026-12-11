import SwiftUI
import AppKit
import MoleCore

struct RunSettingsView: View {
    @EnvironmentObject var model: MoleModel
    var body: some View {
        HStack(spacing:14) {
            Toggle(isOn:$model.preview){ VStack(alignment:.leading,spacing:3){Text("Chạy thử (dry-run)").font(.system(size:13,weight:.medium));Text("Xem trước, không thay đổi tệp").font(.system(size:11)).foregroundStyle(.secondary) } }.toggleStyle(.switch).controlSize(.small)
            if model.selected.id == "uninstall" { Divider().frame(height:36);Text("Chọn ứng dụng bên dưới để xem trước hoặc gỡ").font(.system(size:11)).foregroundStyle(.secondary) }
            if model.selected.id == "analyze" { Divider().frame(height:36);TextField("Đường dẫn (để trống = toàn máy)",text:$model.path).textFieldStyle(.roundedBorder).font(.system(size:12)) }
        }.padding(14).frame(maxWidth:.infinity,alignment:.leading).background(BoardTheme.panel,in:RoundedRectangle(cornerRadius:12))
    }
}
