import Foundation
import CoreLocation
import MapKit

final class TrackingViewModel: BaseViewModel, LocationTrackingDelegate {
    
    private(set) var currentCoordinate: CLLocationCoordinate2D?
    private(set) var geofenceArea: GeofenceArea?
    private(set) var isInsideCampus: Bool = false
    private(set) var distanceFromCampusCenter: Double = 0.0
    private(set) var pathCoordinates: [CLLocationCoordinate2D] = []
    
    var onLocationUpdated: ((CLLocationCoordinate2D) -> Void)?
    var onGeofenceStatusChanged: ((Bool, Double) -> Void)?
    
    override init() {
        super.init()
        LocationTrackingService.shared.delegate = self
    }
    
    func startSocietyCampusTracking(campusCenter: CLLocationCoordinate2D, radiusMeters: Double = 300.0) {
        let area = GeofenceArea(center: campusCenter, radiusInMeters: radiusMeters, name: "Society Boundary")
        self.geofenceArea = area
        
        LocationTrackingService.shared.requestPermissions()
        LocationTrackingService.shared.startLiveTracking(withGeofence: area)
        setState(.loading)
    }
    
    func stopTracking() {
        LocationTrackingService.shared.stopLiveTracking()
    }
    
    // MARK: - LocationTrackingDelegate
    func didUpdateUserLocation(_ location: CLLocation) {
        setState(.success)
        self.currentCoordinate = location.coordinate
        self.pathCoordinates.append(location.coordinate)
        self.onLocationUpdated?(location.coordinate)
    }
    
    func didChangeGeofenceStatus(isInside: Bool, area: GeofenceArea, currentDistance: Double) {
        self.isInsideCampus = isInside
        self.distanceFromCampusCenter = currentDistance
        self.onGeofenceStatusChanged?(isInside, currentDistance)
    }
    
    func didFailLocationWithError(_ error: Error) {
        setState(.error(error.localizedDescription))
    }
}
