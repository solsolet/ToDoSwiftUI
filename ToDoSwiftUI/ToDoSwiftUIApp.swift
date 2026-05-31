//
//  ToDoSwiftUIApp.swift
//  ToDoSwiftUI
//
//  Created by Miguel Angel Lozano Ortega on 30/1/24.
//

import SwiftUI

// MARK: - AppDelegate

class AppDelegate: NSObject, UIApplicationDelegate {
    
    let notificationManager = NotificationManager()

    func application(_ application: UIApplication, didFinishLaunchingWithOptions
                     launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil,) -> Bool {
        notificationManager.setup()
        return true
    }
}

// MARK: - App Entry Point

@main
struct ToDoSwiftUIApp: App {
    
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
    @State private var model = ToDoModel()

    var body: some Scene {
        WindowGroup {
            ToDoList()
                .environment(model)
                .environment(delegate.notificationManager)
        }
    }
}
