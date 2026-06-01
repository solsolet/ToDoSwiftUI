//
//  CloudKitManager.swift
//  ToDoSwiftUI
//
//  Created by Máster Móviles on 1/6/26.
//

import Foundation
import CloudKit

class CloudKitManager {

    private let privateDB = CKContainer.default().privateCloudDatabase
    private let publicDB  = CKContainer.default().publicCloudDatabase

    // The record type name and field name must EXACTLY match what's in CloudKit Console
    static let recordType  = "Tarea"
    static let fieldNombre = "nombre"

    // MARK: - Private database

    /// Fetches all tasks from the current user's private iCloud database.
    func loadPrivateTasks() async -> [ToDoItem] {
        let query = CKQuery(
            recordType: Self.recordType,
            predicate: NSPredicate(value: true)   // all records
        )
        do {
            let (matchResults, _) = try await privateDB.records(matching: query)
            return matchResults.compactMap { _, result -> ToDoItem? in
                guard case .success(let record) = result,
                      let nombre = record[Self.fieldNombre] as? String
                else { return nil }
                return ToDoItem(nombreItem: nombre, recordID: record.recordID, publica: false)
            }
        } catch {
            print("[CloudKit] ❌ loadPrivateTasks: \(error.localizedDescription)")
            return []
        }
    }

    /// Saves a task to the private database. Returns the new CKRecord.ID on success.
    func savePrivateTask(_ item: ToDoItem) async -> CKRecord.ID? {
        let record = CKRecord(recordType: Self.recordType)
        record[Self.fieldNombre] = item.nombreItem as CKRecordValue
        do {
            let saved = try await privateDB.save(record)
            print("[CloudKit] ✅ Saved private: '\(item.nombreItem)'")
            return saved.recordID
        } catch {
            print("[CloudKit] ❌ savePrivateTask: \(error.localizedDescription)")
            return nil
        }
    }

    /// Deletes multiple records from a database in a single batch request
    func deleteRecords(_ recordIDs: [CKRecord.ID], from db: CKDatabase) async {
        guard !recordIDs.isEmpty else { return }

        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            let operation = CKModifyRecordsOperation(
                recordsToSave: nil,
                recordIDsToDelete: recordIDs
            )
            operation.qualityOfService = .userInitiated

            operation.perRecordDeleteBlock = { recordID, result in
                switch result {
                case .success:
                    print("[CloudKit] ✅ Deleted \(recordID.recordName)")
                case .failure(let error):
                    print("[CloudKit] ❌ Could not delete \(recordID.recordName): \(error.localizedDescription)")
                }
            }

            // Resumes the async continuation when the whole batch is done
            operation.modifyRecordsResultBlock = { _ in
                continuation.resume()
            }

            db.add(operation)
        }
    }

    // MARK: - Public database (optional exercise)

    /// Fetches all tasks from the shared public database (visible to all users).
    func loadPublicTasks() async -> [ToDoItem] {
        let query = CKQuery(
            recordType: Self.recordType,
            predicate: NSPredicate(value: true)
        )
        do {
            let (matchResults, _) = try await publicDB.records(matching: query)
            return matchResults.compactMap { _, result -> ToDoItem? in
                guard case .success(let record) = result,
                      let nombre = record[Self.fieldNombre] as? String
                else { return nil }
                return ToDoItem(nombreItem: nombre, recordID: record.recordID, publica: true)
            }
        } catch {
            print("[CloudKit] ❌ loadPublicTasks: \(error.localizedDescription)")
            return []
        }
    }

    /// Saves a task to the public database. Returns the new CKRecord.ID on success.
    func savePublicTask(_ item: ToDoItem) async -> CKRecord.ID? {
        let record = CKRecord(recordType: Self.recordType)
        record[Self.fieldNombre] = item.nombreItem as CKRecordValue
        do {
            let saved = try await publicDB.save(record)
            print("[CloudKit] ✅ Saved public: '\(item.nombreItem)'")
            return saved.recordID
        } catch {
            print("[CloudKit] ❌ savePublicTask: \(error.localizedDescription)")
            return nil
        }
    }
}
