//
//  AddTask.swift
//  ToDoSwiftUI
//
//  Created by Miguel Angel Lozano Ortega on 13/2/24.
//

import SwiftUI

struct AddTask: View {
    @Environment(\.dismiss) var dismiss
    @Environment(ToDoModel.self) private var model
    
    @State private var nombreItem: String = ""
    @State private var isPublic: Bool = false
    @FocusState private var isFocused: Bool
    
    var body: some View {
            NavigationView {
                List {
                    Section {
                        TextField("Descripción de la tarea", text: $nombreItem)
                            .focused($isFocused)
                    }

                    Section {
                        Toggle(isOn: $isPublic) {
                            Label(
                                isPublic ? "Tarea pública (visible para todos)" : "Tarea privada",
                                systemImage: isPublic ? "globe" : "lock"
                            )
                        }
                        .tint(.blue)
                    }

                    if isPublic {
                        Section {
                            Label(
                                "Esta tarea será visible para todos los usuarios de la app.",
                                systemImage: "info.circle"
                            )
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                        }
                    }
                }
                .navigationTitle("Nueva tarea")
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Guardar") {
                            if !nombreItem.isEmpty {
                                model.addItem(item: ToDoItem(
                                    nombreItem: nombreItem,
                                    publica: isPublic
                                ))
                            }
                            dismiss()
                        }
                    }
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancelar") { dismiss() }
                    }
                }
                .onAppear { isFocused = true }
            }
        }
}

#Preview {
    AddTask()
        .environment(ToDoModel())
}
