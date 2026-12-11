import SwiftUI

struct GatekeeperHelpView: View {
    @Environment(\.dismiss) private var dismiss

    private let steps = [
        "Chọn Done để đóng cảnh báo macOS.",
        "Mở Apple menu > System Settings > Privacy & Security.",
        "Kéo xuống phần Security, rồi chọn Open Anyway cạnh thông báo về Mole Desk.",
        "Chọn Open ở cảnh báo xác nhận. Nhập mật khẩu Mac nếu được yêu cầu."
    ]

    var body: some View {
        ScrollView {
        VStack(alignment: .leading, spacing: 18) {
            HStack(spacing: 12) {
                Image(systemName: "hand.raised.square.fill")
                    .font(.system(size: 28))
                    .foregroundStyle(BoardTheme.accent)
                VStack(alignment: .leading, spacing: 4) {
                    Text("Mở Mole Desk lần đầu")
                        .font(.title2.bold())
                    Text("Cho phép ứng dụng trong cài đặt macOS")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }

            VStack(alignment: .leading, spacing: 14) {
                ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
                    HStack(alignment: .top, spacing: 12) {
                        Text("\(index + 1)")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(BoardTheme.canvas)
                            .frame(width: 24, height: 24)
                            .background(BoardTheme.accent, in: Circle())
                        Text(step)
                            .font(.system(size: 13))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(BoardTheme.panel, in: RoundedRectangle(cornerRadius: 12))

            Label("Chỉ tiếp tục nếu bạn đã tải ứng dụng từ nguồn đáng tin cậy. Không cần tắt Gatekeeper.", systemImage: "info.circle")
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            VStack(alignment: .leading, spacing: 8) {
                Text("Về quyền truy cập dữ liệu ứng dụng")
                    .font(.headline)
                Text("Khi Mole quét dữ liệu của các ứng dụng khác, macOS có thể hỏi quyền truy cập. Để giảm các lần hỏi, mở System Settings > Privacy & Security > Full Disk Access, thêm Mole Desk rồi khởi động lại app.")
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                Text("Full Disk Access cho phép truy cập rộng tới tệp trên máy. Chỉ bật nếu bạn tin cậy bản Mole Desk đang dùng.")
                    .font(.system(size: 11))
                    .foregroundStyle(.orange)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(BoardTheme.panel, in: RoundedRectangle(cornerRadius: 12))

            HStack {
                Link("Hướng dẫn của Apple", destination: URL(string: "https://support.apple.com/en-us/102445")!)
                Spacer()
                Button("Đóng") { dismiss() }
                    .keyboardShortcut(.defaultAction)
            }
        }
        .padding(24)
        }
        .frame(width: 480, height: 570)
        .background(BoardTheme.canvas)
    }
}
