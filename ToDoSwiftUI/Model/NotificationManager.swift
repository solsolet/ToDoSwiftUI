//
//  NotificationManager.swift
//  ToDoSwiftUI
//
//  Created by Máster Móviles on 31/5/26.
//

import Foundation
import UserNotifications
import UIKit

@Observable
class NotificationManager: NSObject, UNUserNotificationCenterDelegate {
    private static let pendingActionKey = "pendingNotificationAction"
    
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
    
    /// Reads any action stored in UserDefaults while the app was in background/terminated.
    func checkPendingAction() {
        if let stored = UserDefaults.standard.string(forKey: Self.pendingActionKey) {
            lastActionTitle   = stored
            pendingActionAlert = true
            UserDefaults.standard.removeObject(forKey: Self.pendingActionKey)
            print("[Notifications] 🔔 Pending action restored: \(stored)")
        }
    }
    
    
    func scheduleNotification(completedCount: Int) {
        let content = UNMutableNotificationContent()
        content.title              = "Lista To-Do 📋"
        content.body               = "Has completado \(completedCount) tarea(s). ¡Sigue así!"
        content.sound              = .default
        content.badge              = NSNumber(value: completedCount)
        content.categoryIdentifier = "TODO_REMINDER"   // ← activa las acciones

        // Imagen generada con UIGraphicsImageRenderer → fichero temporal → attachment
        if let attachment = makeCheckmarkAttachment() {
            content.attachments = [attachment]
        }

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 10, repeats: false)
        let request  = UNNotificationRequest(identifier: "todo-\(UUID())",
                                              content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request) { _ in }
    }
    
    /// Creates a teal circle with a white checkmark, saved to a temp PNG file.
    private func makeCheckmarkAttachment() -> UNNotificationAttachment? {
        let size = CGSize(width: 300, height: 300)
        let renderer = UIGraphicsImageRenderer(size: size)
 
        let image = renderer.image { ctx in
            // Teal circle background
            UIColor.systemTeal.setFill()
            ctx.cgContext.fillEllipse(in: CGRect(origin: .zero, size: size))
 
            // White checkmark
            let path = UIBezierPath()
            path.lineWidth    = 26
            path.lineCapStyle = .round
            path.lineJoinStyle = .round
            UIColor.white.setStroke()
            path.move(to:    CGPoint(x: 72,  y: 152))
            path.addLine(to: CGPoint(x: 124, y: 210))
            path.addLine(to: CGPoint(x: 232, y: 92))
            path.stroke()
        }
 
        let fileURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("todo_notif_\(UUID().uuidString).png")
 
        do {
            guard let data = image.pngData() else { return nil }
            try data.write(to: fileURL)
            return try UNNotificationAttachment(identifier: "checkmark-image", url: fileURL)
        } catch {
            print("[Notifications] Attachment error: \(error)")
            return nil
        }
    }
}
