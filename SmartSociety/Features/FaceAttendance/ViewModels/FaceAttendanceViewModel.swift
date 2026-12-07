import UIKit
import CoreLocation

final class FaceAttendanceViewModel: BaseViewModel {
    
    var onAttendanceMarked: ((String, Bool) -> Void)? // (Message, isOfflineSaved)
    var onPendingCountChanged: ((Int) -> Void)?
    var onNetworkStatusChanged: ((Bool) -> Void)?
    
    override init() {
        super.init()
        setupSyncObservers()
    }
    
    private func setupSyncObservers() {
        OfflineSyncManager.shared.onNetworkStatusChanged = { [weak self] isOnline in
            self?.onNetworkStatusChanged?(isOnline)
        }
        
        OfflineSyncManager.shared.onSyncCompleted = { [weak self] _ in
            self?.refreshPendingCount()
        }
    }
    
    func refreshPendingCount() {
        let count = OfflineAttendanceStore.shared.getPendingSyncRecords().count
        self.onPendingCountChanged?(count)
    }
    
    func isOnline() -> Bool {
        return OfflineSyncManager.shared.isConnected
    }
    
    func submitFaceVerification(
        croppedFace: UIImage,
        fullImage: UIImage,
        type: String = "punch_in",
        location: CLLocationCoordinate2D? = nil
    ) {
        guard let user = SessionManager.shared.currentUser,
              let society = SessionManager.shared.currentSociety else {
            return
        }
        
        setState(.loading)
        
        let base64String = croppedFace.jpegData(compressionQuality: 0.7)?.base64EncodedString()
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        let currentFormattedDate = dateFormatter.string(from: Date())
        
        // 1. Check if Offline Mode
        if !OfflineSyncManager.shared.isConnected {
            saveOfflineRecord(
                userId: user.userId,
                userName: user.userName,
                societyId: society.societyId,
                punchType: type,
                dateFormatted: currentFormattedDate,
                location: location,
                base64: base64String
            )
            return
        }
        
        // 2. If Online, make API request
        let endpoint = AppAPIEndpoint.verifyFaceAttendance(
            userId: user.userId,
            societyId: society.societyId,
            faceBase64: base64String ?? "",
            punchType: type
        )
        
        NetworkManager.shared.request(endpoint: endpoint, responseType: BaseApiResponse<String>.self) { [weak self] result in
            guard let self = self else { return }
            
            switch result {
            case .success(let response):
                self.setState(.success)
                self.onAttendanceMarked?(response.message ?? "Face Attendance marked successfully!", false)
                
            case .failure:
                // Network failed mid-request -> Fallback and save to offline store safely
                self.saveOfflineRecord(
                    userId: user.userId,
                    userName: user.userName,
                    societyId: society.societyId,
                    punchType: type,
                    dateFormatted: currentFormattedDate,
                    location: location,
                    base64: base64String
                )
            }
        }
    }
    
    private func saveOfflineRecord(
        userId: String,
        userName: String,
        societyId: String,
        punchType: String,
        dateFormatted: String,
        location: CLLocationCoordinate2D?,
        base64: String?
    ) {
        let record = OfflineAttendanceRecord(
            userId: userId,
            userName: userName,
            societyId: societyId,
            punchType: punchType,
            dateFormatted: dateFormatted,
            latitude: location?.latitude,
            longitude: location?.longitude,
            faceImageBase64: base64,
            isSynced: false
        )
        
        OfflineAttendanceStore.shared.saveOfflineRecord(record)
        setState(.success)
        refreshPendingCount()
        
        let typeStr = punchType == "punch_in" ? "Punch In" : "Punch Out"
        let msg = "💾 [OFFLINE MODE] \(typeStr) recorded locally at \(dateFormatted). Device internet milte hi auto-sync ho jayega!"
        self.onAttendanceMarked?(msg, true)
    }
    
    func manualForceSync() {
        if OfflineSyncManager.shared.isConnected {
            OfflineSyncManager.shared.syncPendingOfflineAttendance()
        } else {
            setState(.error("No internet connection available to sync."))
        }
    }
}
