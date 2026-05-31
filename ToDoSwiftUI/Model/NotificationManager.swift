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
    
    // MARK: - Check for Pending Action (call when app becomes active)
    /// Reads any action stored in UserDefaults while the app was in background/terminated.
    func checkPendingAction() {
        if let stored = UserDefaults.standard.string(forKey: Self.pendingActionKey) {
            lastActionTitle   = stored
            pendingActionAlert = true
            UserDefaults.standard.removeObject(forKey: Self.pendingActionKey)
            print("[Notifications] 🔔 Pending action restored: \(stored)")
        }
    }
    
    
    // MARK: - Schedule: Time Interval (10 seconds)
    func scheduleNotification(completedCount: Int) {
        let content = UNMutableNotificationContent()
        content.title              = "Lista To-Do 📋"
        content.body               = "Has completado \(completedCount) tarea(s). ¡Sigue así!"
        content.sound              = .default
        content.badge              = NSNumber(value: completedCount)
        content.categoryIdentifier = "TODO_REMINDER"   // ← activa las acciones
        content.userInfo           = ["completedCount": completedCount]

        // Imagen generada con UIGraphicsImageRenderer → fichero temporal → attachment
        if let attachment = makeCheckmarkAttachment() {
            content.attachments = [attachment]
        }

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 10, repeats: false)
        
        let request  = UNNotificationRequest(identifier: "todo-\(UUID().uuidString)",
                                             content: content,
                                             trigger: trigger)
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error { print("[Notifications] Schedule error: \(error.localizedDescription)") }
            else         { print("[Notifications] ✅ Notification scheduled — fires in 10 s") }
        }
    }
    
    // MARK: - Schedule: Calendar Trigger
     
    func scheduleCalendarNotification(at date: Date, completedCount: Int) {
        let content = UNMutableNotificationContent()
        content.title            = "Lista To-Do 📋"
        content.subtitle         = "Recordatorio programado"
        content.body             = "Tienes \(completedCount) tarea(s) completadas."
        content.sound            = .default
        content.categoryIdentifier = "TODO_REMINDER"
 
        // Use only hour + minute so it fires at the chosen time today
        let components = Calendar.current.dateComponents([.hour, .minute], from: date)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
 
        let request = UNNotificationRequest(
            identifier: "todo-calendar-\(UUID().uuidString)",
            content: content,
            trigger: trigger
        )
 
        UNUserNotificationCenter.current().add(request) { error in
            if let error { print("[Notifications] Calendar error: \(error.localizedDescription)") }
            else {
                let fmt = DateFormatter(); fmt.timeStyle = .short
                print("[Notifications] 📅 Calendar notification scheduled for \(fmt.string(from: date))")
            }
        }
    }
    
    // MARK: - UNUserNotificationCenterDelegate
     
    /// App is in foreground when notification fires — show it as a banner anyway.
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        print("[Notifications] willPresent — app in foreground, showing banner")
        completionHandler([.banner, .sound, .badge])
    }
 
    /// User tapped an action or opened the notification.
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                didReceive response: UNNotificationResponse,
                                withCompletionHandler completionHandler: @escaping () -> Void) {
        let title = humanReadableAction(response.actionIdentifier)
        print("[Notifications] didReceive — action: \(title)")
 
        // Persist in UserDefaults so it survives if the app was terminated
        UserDefaults.standard.set(title, forKey: Self.pendingActionKey)
 
        // Also update observable state immediately (covers foreground + background cases)
        DispatchQueue.main.async {
            self.lastActionTitle   = title
            self.pendingActionAlert = true
        }
 
        completionHandler()
    }
 
    // MARK: - Private Helpers
 
    private func humanReadableAction(_ identifier: String) -> String {
        switch identifier {
        case "VER_TAREAS":                           return "Ver tareas"
        case "DESCARTAR":                            return "Descartar"
        case UNNotificationDefaultActionIdentifier:  return "Abrir la app"
        case UNNotificationDismissActionIdentifier:  return "Ignorar"
        default:                                     return identifier
        }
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
