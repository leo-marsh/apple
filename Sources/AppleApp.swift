//
//  AppleApp.swift — apple 入口
//

import SwiftUI

@main
struct AppleApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .statusBarHidden(false)
                .persistentSystemOverlays(.hidden)   // 让面板更贴近"覆盖层"质感
        }
    }
}

