//
//  ToDoData.swift
//  ToDoSwiftUI
//
//  Created by Miguel Angel Lozano Ortega on 30/1/24.
//

//  ToDoModel.swift

import Foundation
import CloudKit

@Observable
class ToDoModel {

    var toDoItems: [ToDoItem] = []
    var itemsTerminados: Int = 0
    var isLoadingFromCloud = false   // drives a loading overlay in the UI

    private let kvStore = NSUbiquitousKeyValueStore.default
    private let ckMgr   = CloudKitManager()

    private static let kvKey = "itemsTerminados"

    // MARK: - Init

    init() {
        let ok = kvStore.synchronize()
        print("[KVStore] \(ok ? "✅ Synchronized" : "⚠️ Sync failed — iCloud not available or entitlements missing")")
        loadItemsTerminadosFromKVStore()

        // Listen for changes made on other devices
        NotificationCenter.default.addObserver(
            forName: NSUbiquitousKeyValueStore.didChangeExternallyNotification,
            object: kvStore,
            queue: .main
        ) { [weak self] _ in
            self?.loadItemsTerminadosFromKVStore()
            print("[KVStore] External change — itemsTerminados = \(self?.itemsTerminados ?? -1)")
        }
    }

    // MARK: - iCloud Key-Value Store

    func synchronizeKVStore() {
        _ = kvStore.synchronize()
        loadItemsTerminadosFromKVStore()
    }

    private func loadItemsTerminadosFromKVStore() {
        itemsTerminados = Int(kvStore.longLong(forKey: Self.kvKey))
    }

    private func saveItemsTerminadosToKVStore() {
        kvStore.set(Int64(itemsTerminados), forKey: Self.kvKey)
        _ = kvStore.synchronize()
        print("[KVStore] Saved itemsTerminados = \(itemsTerminados)")
    }

    // MARK: - CloudKit

    func loadTasksFromCloudKit() async {
        await MainActor.run { isLoadingFromCloud = true }

        // Run both queries concurrently with async let
        async let privateTasks = ckMgr.loadPrivateTasks()
        async let publicTasks  = ckMgr.loadPublicTasks()

        let all = await privateTasks + publicTasks

        await MainActor.run {
            toDoItems = all
            isLoadingFromCloud = false
        }
    }

    // MARK: - Task operations

    func addItem(item: ToDoItem) {
        toDoItems.append(item)

        // background
        Task {
            let recordID: CKRecord.ID?
            if item.publica {
                recordID = await ckMgr.savePublicTask(item)
            } else {
                recordID = await ckMgr.savePrivateTask(item)
            }
            // Store the recordID so we can delete this record later.
            await MainActor.run {
                if let idx = toDoItems.firstIndex(where: { $0.id == item.id }) {
                    toDoItems[idx].recordID = recordID
                }
            }
        }
    }

    func addItem(nombreItem: String) {
        addItem(item: ToDoItem(nombreItem: nombreItem))
    }

    func removeCompletedItems() {
        var pending:   [ToDoItem] = []
        var completed: [ToDoItem] = []

        for item in toDoItems {
            if item.completado { completed.append(item) }
            else               { pending.append(item)  }
        }

        // Update local state immediately
        toDoItems = pending
        itemsTerminados += completed.count

        // Persist the new count to iCloud Key-Value Store
        saveItemsTerminadosToKVStore()

        // Delete the completed records from CloudKit in the background
        Task {
            // Collect record IDs, split by database
            let privateIDs = completed.compactMap { !$0.publica ? $0.recordID : nil }
            // Public tasks: you may not own them, so just leave the CloudKit record.
            //let publicIDs  = completed.compactMap {  $0.publica ? $0.recordID : nil }
            
            
            // The task is already removed from your local list and counted in itemsTerminados
            let skipped = completed.filter { $0.publica }
            if !skipped.isEmpty {
                print("[CloudKit] ℹ️ \(skipped.count) public task(s) removed locally but kept in CloudKit (not your record)")
            }
            
            // One batch request per database instead of N individual requests
            await ckMgr.deleteRecords(privateIDs, from: CKContainer.default().privateCloudDatabase)
            //await ckMgr.deleteRecords(publicIDs,  from: CKContainer.default().publicCloudDatabase)
        }
    }
}
