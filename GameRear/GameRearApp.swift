//
//  GameRearApp.swift
//  GameRear
//
//  App entry point — injects AppStore, applies theme, styles nav bar.
//

import SwiftUI

@main
struct GameRearApp: App {
    @StateObject private var store = AppStore()
    @AppStorage("themeMode") private var themeModeRaw = ThemeMode.system.rawValue

    init() {
        // Themed navigation bar (iOS-14 safe global appearance)
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(GR.bg)
        appearance.shadowColor = .clear
        appearance.titleTextAttributes = [.foregroundColor: UIColor(GR.textPrimary)]
        appearance.largeTitleTextAttributes = [.foregroundColor: UIColor(GR.textPrimary)]
        UINavigationBar.appearance().standardAppearance = appearance
        UINavigationBar.appearance().scrollEdgeAppearance = appearance
        UINavigationBar.appearance().compactAppearance = appearance
        UINavigationBar.appearance().tintColor = UIColor(GR.primaryActive)
        UITextView.appearance().backgroundColor = .clear
    }

    private var themeMode: ThemeMode { ThemeMode(rawValue: themeModeRaw) ?? .system }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .preferredColorScheme(themeMode.colorScheme)
        }
    }
}
