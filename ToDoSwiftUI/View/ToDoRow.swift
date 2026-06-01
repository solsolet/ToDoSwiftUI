//
//  ToDoRow.swift
//  ToDoSwiftUI
//
//  Created by Miguel Angel Lozano Ortega on 30/1/24.
//

import SwiftUI

struct ToDoRow: View {
    var item: ToDoItem
    
    var body: some View {
        HStack {
            Text(item.nombreItem)
                .foregroundStyle(item.publica ? Color.blue : Color.primary)
            // Small globe badge for public tasks
            if item.publica {
                Image(systemName: "globe")
                    .font(.caption)
                    .foregroundStyle(.blue)
            }
            Spacer()
            
            if item.completado {
                Image(systemName: "checkmark")
                    .foregroundStyle(.green)
            }
        }
    }
}

#Preview {
    ToDoRow(item: ToDoItem(nombreItem: "Item de ejemplo"))
    ToDoRow(item: ToDoItem(nombreItem: "Tarea pública", publica: true))
    ToDoRow(item: ToDoItem(nombreItem: "Completada", completado: true))
}
