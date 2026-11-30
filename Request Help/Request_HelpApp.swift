//
//  Request_HelpApp.swift
//  Request Help
//
//  Created by Ahmad Murad on 30/11/2026.
//

import SwiftUI

@main
struct Request_HelpApp: App {
    @Environment(\.scenePhase) private var scenePhase
    @State private var demo = DemoModel()

    var body: some Scene {
        WindowGroup {
            DemoView(model: demo)
                // Refresh on launch.
                .task { await demo.refresh() }
                // Refresh when coming back to the foreground.
                .onChange(of: scenePhase) { _, phase in
                    if phase == .active {
                        Task { await demo.refresh() }
                    }
                }
        }
    }
}
