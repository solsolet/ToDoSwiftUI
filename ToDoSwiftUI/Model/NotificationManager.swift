//
//  NotificationManager.swift
//  ToDoSwiftUI
//
//  Created by Máster Móviles on 31/5/26.
//

import Foundation
import UserNotifications

@Observable
class NotificationManager: NSObject, UNUserNotificationCenterDelegate {
    var pendingActionAlert = false
    var lastActionTitle   = ""
    
    func setup() {
        UNUserNotificationCenter.current().delegate = self
        requestPermission()
        registerCategories()
    }

    // MARK: - Permission
    func requestPermission() {
        UNUserNotificationCenter.current()
            .requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
                print("Permission granted: \(granted)")
            }
    }
    
    // MARK: - Categories
    func registerCategories() {
        // Action 1 — brings app to foreground
        let verAction = UNNotificationAction(
            identifier: "VER_TAREAS",
            title: "Ver tareas",
            options: [.foreground]
        )
        // Action 2 — destructive, stays in background
        let descartarAction = UNNotificationAction(
            identifier: "DESCARTAR",
            title: "Descartar",
            options: [.destructive]
        )
 
        let category = UNNotificationCategory(
            identifier: "TODO_REMINDER",
            actions: [verAction, descartarAction],
            intentIdentifiers: [],
            options: []
        )
 
        UNUserNotificationCenter.current().setNotificationCategories([category])
        print("[Notifications] Categories registered")
    }
}
