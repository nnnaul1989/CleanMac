import SwiftUI
import AppKit
import MoleCore

struct ContentView: View {
    @EnvironmentObject var model: MoleModel

    var body: some View {
        HStack(spacing: 0) {
            SidebarView().frame(width: 235)
            VStack(spacing: 0) {
                AppHeaderView().padding(.horizontal, 30).padding(.vertical, 22)
                ScrollView {
                    Group {
                        if model.selected.id == "uninstall" { UninstallScreen() }
                        else { DashboardView() }
                    }
                    .padding(30)
                }
            }
        }
        .background { ZStack { BoardTheme.canvas; CircuitBoardBackdrop() }.ignoresSafeArea() }
        .tint(BoardTheme.accent)
        .preferredColorScheme(.dark)
    }
}
