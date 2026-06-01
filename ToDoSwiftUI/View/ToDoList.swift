//
//  ToDoList.swift
//  ToDoSwiftUI
//
//  Created by Miguel Angel Lozano Ortega on 30/1/24.
//

import SwiftUI

struct ToDoList: View {
    
    @Environment(ToDoModel.self)           private var model
    @Environment(NotificationManager.self) private var notificationManager
    @Environment(\.scenePhase)             private var scenePhase
        
    @State var isAddItemPresented : Bool = false

    var body: some View {
        @Bindable var model               = model
        @Bindable var notificationManager = notificationManager
        
        NavigationView {
            ZStack{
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
                // Loading overlay while CloudKit fetches data
                if model.isLoadingFromCloud {
                    ProgressView("Cargando desde iCloud…")
                        .padding()
                        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
                }
            }
            .navigationTitle("Lista To-Do")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    NavigationLink("Done") {
                        DoneTasks()
                    }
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
        // ── Load from CloudKit when the view first appears ────────────────────
        .task {
            await model.loadTasksFromCloudKit()
        }
        // ── Keep KVStore and notification state fresh on foreground ───────────
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active {
                model.synchronizeKVStore()
                notificationManager.checkPendingAction()
            }
        }
        // ── Pull-to-refresh ───────────────────────────────
        .refreshable {
            await model.loadTasksFromCloudKit()
        }
        // ── Alert for notification action ────────────
        .alert("Acción en la notificación", isPresented: $notificationManager.pendingActionAlert) {
            Button("OK") { notificationManager.pendingActionAlert = false }
        } message: {
            Text("Acción escogida:\n\"\(notificationManager.lastActionTitle)\"")
        }
    }
}

#Preview {
    ToDoList()
        .environment(ToDoModel())
        .environment(NotificationManager())
}
