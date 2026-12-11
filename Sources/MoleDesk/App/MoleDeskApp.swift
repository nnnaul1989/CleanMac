import SwiftUI
import MoleCore

@main
struct MoleDeskApp: App {
    @StateObject private var model = MoleModel()
    var body: some Scene {
        WindowGroup {
            ContentView().environmentObject(model).frame(minWidth: 960, minHeight: 680)
                .onAppear { AppBranding.applyToDock() }
        }
        .windowStyle(.titleBar)
    }
}

