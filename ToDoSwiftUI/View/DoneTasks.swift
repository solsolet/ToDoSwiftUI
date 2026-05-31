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
        ScrollView {
            VStack(spacing: 28) {
 
                // ── Completed count card ──────────────────────────────────────
                VStack(spacing: 10) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 64))
                        .foregroundStyle(.green)
 
                    Text("Tareas completadas")
                        .font(.headline)
                        .foregroundStyle(.secondary)
 
                    Text("\(model.itemsTerminados)")
                        .font(.system(size: 72, weight: .bold, design: .rounded))
                }
                .padding(24)
                .frame(maxWidth: .infinity)
                .background(Color(.secondarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .padding(.horizontal)
 
                // ── Mandatory: 10-second interval notification ────────────────
                GroupBox {
                    VStack(alignment: .leading, spacing: 12) {
                        Label("Parte obligatoria", systemImage: "bell.badge")
                            .font(.headline)
 
                        Text("Programa una notificación que aparecerá en **10 segundos** con una imagen y dos acciones.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
 
                        Button(action: scheduleIntervalNotification) {
                            Label("Programar en 10 segundos", systemImage: "timer")
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                        }
                        .buttonStyle(.borderedProminent)
                    }
                }
                .padding(.horizontal)
 
                
            }
            .padding(.top)
        }
        .navigationTitle("Tareas completadas")
        .onAppear {
            model.removeCompletedItems()
        }
        // Confirmation alert after scheduling
        .alert("Notificación programada ✅", isPresented: $showConfirmation) {
            Button("OK") {}
        } message: {
            Text(confirmationMessage)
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
    NavigationView {
        DoneTasks()
            .environment(ToDoModel())
            .environment(NotificationManager())
    }
}
