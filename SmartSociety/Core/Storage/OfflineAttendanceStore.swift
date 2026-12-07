import UIKit
import CoreLocation

public struct OfflineAttendanceRecord: Codable {
    public let recordId: String
    public let userId: String
    public let userName: String
    public let societyId: String
    public let punchType: String // "punch_in" or "punch_out"
    public let timestamp: Double
    public let dateFormatted: String
    public let latitude: Double?
    public let longitude: Double?
    public let faceImageBase64: String?
    public var isSynced: Bool
    public var syncRetryCount: Int
    
    public init(
        recordId: String = UUID().uuidString,
        userId: String,
        userName: String,
        societyId: String,
        punchType: String,
        timestamp: Double = Date().timeIntervalSince1970,
        dateFormatted: String,
        latitude: Double? = nil,
        longitude: Double? = nil,
        faceImageBase64: String? = nil,
        isSynced: Bool = false,
        syncRetryCount: Int = 0
    ) {
        self.recordId = recordId
        self.userId = userId
        self.userName = userName
        self.societyId = societyId
        self.punchType = punchType
        self.timestamp = timestamp
        self.dateFormatted = dateFormatted
        self.latitude = latitude
        self.longitude = longitude
        self.faceImageBase64 = faceImageBase64
        self.isSynced = isSynced
        self.syncRetryCount = syncRetryCount
    }
}

public final class OfflineAttendanceStore {
    
    public static let shared = OfflineAttendanceStore()
    private let storageKey = "com.smartsociety.offline.attendance.records"
    private let enrolledFacesKey = "com.smartsociety.offline.enrolled.faces"
    
    private let fileQueue = DispatchQueue(label: "com.smartsociety.offline.store.queue", attributes: .concurrent)
    
    private init() {}
    
    // MARK: - Offline Attendance Records
    public func saveOfflineRecord(_ record: OfflineAttendanceRecord) {
        fileQueue.async(flags: .barrier) {
            var records = self.getAllRecords()
            records.append(record)
            self.persistRecords(records)
        }
    }
    
    public func getAllRecords() -> [OfflineAttendanceRecord] {
        var result: [OfflineAttendanceRecord] = []
        fileQueue.sync {
            guard let data = UserDefaults.standard.data(forKey: storageKey),
                  let decoded = try? JSONDecoder().decode([OfflineAttendanceRecord].self, from: data) else {
                result = []
                return
            }
            result = decoded
        }
        return result
    }
    
    public func getPendingSyncRecords() -> [OfflineAttendanceRecord] {
        return getAllRecords().filter { !$0.isSynced }
    }
    
    public func markRecordAsSynced(recordId: String) {
        fileQueue.async(flags: .barrier) {
            var records = self.getAllRecords()
            if let index = records.firstIndex(where: { $0.recordId == recordId }) {
                records[index].isSynced = true
                self.persistRecords(records)
            }
        }
    }
    
    public func removeSyncedRecords() {
        fileQueue.async(flags: .barrier) {
            let pending = self.getAllRecords().filter { !$0.isSynced }
            self.persistRecords(pending)
        }
    }
    
    private func persistRecords(_ records: [OfflineAttendanceRecord]) {
        if let data = try? JSONEncoder().encode(records) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }
    
    // MARK: - Enrolled Offline Face Templates Cache
    public func cacheEnrolledFace(userId: String, name: String, imageBase64: String) {
        var faces = getEnrolledFaces()
        faces[userId] = ["name": name, "image": imageBase64]
        UserDefaults.standard.set(faces, forKey: enrolledFacesKey)
    }
    
    public func getEnrolledFaces() -> [String: [String: String]] {
        return UserDefaults.standard.dictionary(forKey: enrolledFacesKey) as? [String: [String: String]] ?? [:]
    }
}
