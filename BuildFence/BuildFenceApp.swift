//
//  BuildFenceApp.swift
//  BuildFence
//

import SwiftUI

@main
struct BuildFenceApp: App {
    @StateObject private var appState = AppState()
    @StateObject private var runStore = RunStore()
    @StateObject private var reminders = ReminderManager()

    init() {
        // TextEditor uses a UITextView under the hood — clear its bg so our cards show through.
        UITextView.appearance().backgroundColor = .clear
        // Theme the system switches/sliders to brand orange (dodges iOS-15 tint deprecations).
        UISwitch.appearance().onTintColor = UIColor(rgb: 0xF87A1B)
        // Navigation bar: translucent over the navy background, light titles.
        let nav = UINavigationBar.appearance()
        nav.tintColor = UIColor(rgb: 0xF87A1B)
        nav.titleTextAttributes = [.foregroundColor: UIColor(rgb: 0xEAF1FF)]
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(appState)
                .environmentObject(runStore)
                .environmentObject(reminders)
                // Theme switching applied app-wide — repaints everything immediately.
                .preferredColorScheme(appState.colorScheme)
        }
    }
}
