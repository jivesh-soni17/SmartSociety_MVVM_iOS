import Foundation
import Network
import UIKit

public final class OfflineSyncManager {
    
    public static let shared = OfflineSyncManager()
    
    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "com.smartsociety.network.monitor")
    
    public private(set) var isConnected: Bool = true
    public private(set) var isSyncing: Bool = false
    
    public var onNetworkStatusChanged: ((Bool) -> Void)?
    public var onSyncProgress: ((Int, Int) -> Void)? // (syncedCount, remainingCount)
    public var onSyncCompleted: ((Int) -> Void)? // totalSynced
    
    private init() {
        setupNetworkMonitoring()
    }
    
    public func startMonitoring() {
        monitor.start(queue: queue)
    }
    
    public func stopMonitoring() {
        monitor.cancel()
    }
    
    private func setupNetworkMonitoring() {
        monitor.pathUpdateHandler = { [weak self] path in
            guard let self = self else { return }
            let isOnline = path.status == .satisfied
            let statusChanged = self.isConnected != isOnline
            self.isConnected = isOnline
            
            DispatchQueue.main.async {
                if statusChanged {
                    self.onNetworkStatusChanged?(isOnline)
                }
                
                if isOnline && !self.isSyncing {
                    self.syncPendingOfflineAttendance()
                }
            }
        }
    }
    
    public func syncPendingOfflineAttendance() {
        let pending = OfflineAttendanceStore.shared.getPendingSyncRecords()
        guard !pending.isEmpty, isConnected, !isSyncing else { return }
        
        self.isSyncing = true
        let totalRecords = pending.count
        var completedCount = 0
        
        let dispatchGroup = DispatchGroup()
        
        for record in pending {
            dispatchGroup.enter()
            
            let endpoint = AppAPIEndpoint.verifyFaceAttendance(
                userId: record.userId,
                societyId: record.societyId,
                faceBase64: record.faceImageBase64 ?? "",
                punchType: record.punchType
            )
            
            NetworkManager.shared.request(endpoint: endpoint, responseType: BaseApiResponse<String>.self) { result in
                switch result {
                case .success:
                    OfflineAttendanceStore.shared.markRecordAsSynced(recordId: record.recordId)
                    completedCount += 1
                    DispatchQueue.main.async {
                        self.onSyncProgress?(completedCount, totalRecords - completedCount)
                    }
                case .failure(let error):
                    print("Failed to sync record \(record.recordId): \(error.localizedDescription)")
                }
                dispatchGroup.leave()
            }
        }
        
        dispatchGroup.notify(queue: .main) { [weak self] in
            guard let self = self else { return }
            self.isSyncing = false
            OfflineAttendanceStore.shared.removeSyncedRecords()
            self.onSyncCompleted?(completedCount)
        }
    }
}
