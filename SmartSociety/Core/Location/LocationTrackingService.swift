import Foundation
import CoreLocation
import MapKit

public struct GeofenceArea {
    public let center: CLLocationCoordinate2D
    public let radiusInMeters: Double
    public let name: String
    
    public init(center: CLLocationCoordinate2D, radiusInMeters: Double, name: String) {
        self.center = center
        self.radiusInMeters = radiusInMeters
        self.name = name
    }
}

public protocol LocationTrackingDelegate: AnyObject {
    func didUpdateUserLocation(_ location: CLLocation)
    func didChangeGeofenceStatus(isInside: Bool, area: GeofenceArea, currentDistance: Double)
    func didFailLocationWithError(_ error: Error)
}

public final class LocationTrackingService: NSObject {
    
    public static let shared = LocationTrackingService()
    
    public weak var delegate: LocationTrackingDelegate?
    
    private let locationManager = CLLocationManager()
    public private(set) var currentLocation: CLLocation?
    public var activeGeofence: GeofenceArea?
    
    private var isTrackingActive = false
    
    private override init() {
        super.init()
        setupLocationManager()
    }
    
    private func setupLocationManager() {
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBestForNavigation
        locationManager.distanceFilter = 5.0 // Update every 5 meters
        locationManager.allowsBackgroundLocationUpdates = false
        locationManager.pausesLocationUpdatesAutomatically = false
    }
    
    public func requestPermissions() {
        locationManager.requestWhenInUseAuthorization()
    }
    
    public func startLiveTracking(withGeofence area: GeofenceArea? = nil) {
        self.activeGeofence = area
        self.isTrackingActive = true
        locationManager.startUpdatingLocation()
        locationManager.startUpdatingHeading()
    }
    
    public func stopLiveTracking() {
        self.isTrackingActive = false
        locationManager.stopUpdatingLocation()
        locationManager.stopUpdatingHeading()
    }
    
    public func calculateDistance(from: CLLocationCoordinate2D, to: CLLocationCoordinate2D) -> Double {
        let loc1 = CLLocation(latitude: from.latitude, longitude: from.longitude)
        let loc2 = CLLocation(latitude: to.latitude, longitude: to.longitude)
        return loc1.distance(from: loc2)
    }
    
    public func isInsideGeofence(coordinate: CLLocationCoordinate2D, area: GeofenceArea) -> (isInside: Bool, distance: Double) {
        let distance = calculateDistance(from: coordinate, to: area.center)
        let isInside = distance <= area.radiusInMeters
        return (isInside, distance)
    }
}

// MARK: - CLLocationManagerDelegate
extension LocationTrackingService: CLLocationManagerDelegate {
    public func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        self.currentLocation = location
        self.delegate?.didUpdateUserLocation(location)
        
        if let geofence = activeGeofence {
            let result = isInsideGeofence(coordinate: location.coordinate, area: geofence)
            self.delegate?.didChangeGeofenceStatus(isInside: result.isInside, area: geofence, currentDistance: result.distance)
        }
    }
    
    public func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        self.delegate?.didFailLocationWithError(error)
    }
}
