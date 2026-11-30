//
//  Request_HelpApp.swift
//  Request Help
//
//  Created by Ahmad Murad on 30/11/2026.
//

import SwiftUI
import SwiftData

@main
struct Request_HelpApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Item.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    @Environment(\.scenePhase) private var scenePhase
    @State private var store = ConfigStore(
        service: MockConfigService(responses: [MockResponse(configData: BundledConfig.data ?? Data())])
    )

    var body: some Scene {
        WindowGroup {
            ContentView(store: store)
                // Refresh on launch.
                .task { _ = await store.refresh() }
                // Refresh when coming back to the foreground.
                .onChange(of: scenePhase) { _, phase in
                    if phase == .active {
                        Task { _ = await store.refresh() }
                    }
                }
        }
        .modelContainer(sharedModelContainer)
    }
}
