//
//  ToDoList.swift
//  ToDoSwiftUI
//
//  Created by Miguel Angel Lozano Ortega on 30/1/24.
//

import SwiftUI

struct ToDoList: View {
    
    @Environment(ToDoModel.self) private var model
    @Environment(NotificationManager.self) private var notificationManager
    @Environment(\.scenePhase)             private var scenePhase
        
    @State var isAddItemPresented : Bool = false

    var body: some View {
        @Bindable var model = model
        @Bindable var notificationManager = notificationManager
        
        NavigationView {
            List() {
                ForEach($model.toDoItems) { $item in
                    ToDoRow(item: item)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            item.completado.toggle()
                            item.fechaFinalizacion = Date()
                        }
                }
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    NavigationLink("Done") {
                        DoneTasks()
                    }
                    .navigationTitle("Lista To-Do")
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Add Item", systemImage: "plus") {
                        self.isAddItemPresented = true
                    }
                }
            }
            .sheet(isPresented: $isAddItemPresented) {
                // Creamos vista modal para añadir una nueva tarea
                AddTask()
            }
        }
        .onAppear { notificationManager.checkPendingAction() }
        // ── Check every time the app comes back to the foreground ────────────
                .onChange(of: scenePhase) { _, newPhase in
                    if newPhase == .active {
                        notificationManager.checkPendingAction()
                    }
                }
        // ── Alert shown after any notification interaction ───────────────────
        .alert("Acción en la notificación", isPresented: $notificationManager.pendingActionAlert) {
            Button("OK") {
                notificationManager.pendingActionAlert = false
            }
        } message: {
            Text("El usuario escogió la acción:\n\n" + notificationManager.lastActionTitle + "")
        }
    }
    
}

#Preview {
    ToDoList()
        .environment(ToDoModel())
        .environment(NotificationManager())
}

