//
//  ToDoItem.swift
//  ToDoSwiftUI
//
//  Created by Miguel Angel Lozano Ortega on 30/1/24.
//

import Foundation
import CloudKit

struct ToDoItem: Identifiable {
    var id = UUID()
    var nombreItem: String
    var completado: Bool = false
    var fechaFinalizacion: Date? = nil
    var recordID: CKRecord.ID? = nil    // to delete the record when a task is completed
    var publica: Bool = false           // (optional exercise): true = stored in public database, shown in blue
}
