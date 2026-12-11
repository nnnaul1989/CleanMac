import SwiftUI
import AppKit

struct AboutView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 14) {
            Image(nsImage: AppBranding.icon)
                .resizable()
                .frame(width: 76, height: 76)
                .clipShape(RoundedRectangle(cornerRadius: 18))
                .shadow(color: BoardTheme.accent.opacity(0.24), radius: 12)

            VStack(spacing: 4) {
                Text("Mole Desk").font(.title2.bold())
                Text("Dọn dẹp Mac bằng Mole")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Rectangle().fill(BoardTheme.border).frame(height: 1).padding(.vertical, 4)

            VStack(spacing: 4) {
                Text("ĐƯỢC TẠO BỞI")
                    .font(.caption2.bold())
                    .tracking(1)
                    .foregroundStyle(.secondary)
                Text("Nguyen Ngo Luan")
                    .font(.system(size: 16, weight: .semibold))
            }

            Text("Phiên bản 1.0")
                .font(.caption)
                .foregroundStyle(.tertiary)

            Button("Đóng") { dismiss() }
                .keyboardShortcut(.defaultAction)
                .padding(.top, 4)
        }
        .padding(28)
        .frame(width: 320)
        .background(BoardTheme.canvas)
    }
}
