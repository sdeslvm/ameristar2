//
//  AmeristarPowerApp.swift
//  AmeristarPower

import SwiftUI

@main
struct AmeristarPowerApp: App {
    @UIApplicationDelegateAdaptor(AmeristarPowerAppDelegate.self) private var appDelegate

    var body: some Scene {
        WindowGroup {
            AmeristarPowerGameInitialView()
        }
    }
}

