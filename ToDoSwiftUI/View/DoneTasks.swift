//
//  DoneTasks.swift
//  ToDoSwiftUI
//
//  Created by Miguel Angel Lozano Ortega on 13/2/24.
//

import SwiftUI

struct DoneTasks: View {
    @Environment(ToDoModel.self) private var model
    @Environment(NotificationManager.self) private var notificationManager
    
    // Controls the confirmation alert after pressing a schedule button
    @State private var showConfirmation    = false
    @State private var confirmationMessage = ""
    
    var body: some View {
        VStack {
            Text("Se han completado \(model.itemsTerminados) items")
            Button(action: scheduleIntervalNotification) {
                Label("Programar en 10 segundos", systemImage: "timer")
            }
            .buttonStyle(.borderedProminent)
        }
        .onAppear() {
            model.removeCompletedItems()
        }
    }
    
    // MARK: - Actions
     
    private func scheduleIntervalNotification() {
        notificationManager.scheduleNotification(completedCount: model.itemsTerminados)
        confirmationMessage = "Recibirás una notificación en 10 segundos.\n\nVe a la pantalla de inicio del simulador (Device › Home o Cmd+H) para verla llegar."
        showConfirmation = true
    }
}

#Preview {
    DoneTasks()
        .environment(ToDoModel())
}
