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
    let model               = ToDoModel()

    func application(_ application: UIApplication, didFinishLaunchingWithOptions
                     launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil,) -> Bool {
        notificationManager.setup()
        model.synchronizeKVStore()
        
        return true
    }
}

// MARK: - App Entry Point

@main
struct ToDoSwiftUIApp: App {
    
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate

    var body: some Scene {
        WindowGroup {
            ToDoList()
                .environment(delegate.model)
                .environment(delegate.notificationManager)
        }
    }
}
