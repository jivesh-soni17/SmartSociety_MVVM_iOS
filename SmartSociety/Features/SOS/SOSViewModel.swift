import Foundation
import CoreLocation
import AVFoundation

final class SOSViewModel: BaseViewModel {
    
    private var audioPlayer: AVAudioPlayer?
    var onAlertBroadcasted: ((String) -> Void)?
    
    func triggerEmergencySOS(type: String, location: CLLocationCoordinate2D?) {
        guard let user = SessionManager.shared.currentUser,
              let society = SessionManager.shared.currentSociety else {
            return
        }
        
        setState(.loading)
        
        playEmergencySiren()
        
        let endpoint = AppAPIEndpoint.triggerSOS(
            societyId: society.societyId,
            unitId: society.unitId,
            userId: user.userId,
            emergencyType: type,
            latitude: location?.latitude,
            longitude: location?.longitude
        )
        
        NetworkManager.shared.request(endpoint: endpoint, responseType: BaseApiResponse<String>.self) { [weak self] result in
            guard let self = self else { return }
            self.setState(.success)
            self.onAlertBroadcasted?("Emergency Siren & Guard alert broadcasted for unit \(society.unitName)!")
        }
    }
    
    func playEmergencySiren() {
        guard let soundURL = Bundle.main.url(forResource: "siren", withExtension: "mp3") else { return }
        do {
            audioPlayer = try AVAudioPlayer(contentsOf: soundURL)
            audioPlayer?.numberOfLoops = -1 // Infinite loop until dismissed
            audioPlayer?.play()
        } catch {
            print("Audio error: \(error)")
        }
    }
    
    func stopSiren() {
        audioPlayer?.stop()
        audioPlayer = nil
    }
}
