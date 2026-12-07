import Foundation
import CoreLocation

public enum TrackingTargetType: String, Codable {
    case societySecurityPatrol = "Security Guard Patrol"
    case staffAttendance = "Staff / Maid Attendance"
    case deliveryBoy = "Delivery Partner"
    case visitorCab = "Visitor / Cab"
}

public struct TrackingLocationPoint: Codable {
    public let latitude: Double
    public let longitude: Double
    public let timestamp: Double
    public let speed: Double?
}

public struct LiveTrackingSession: Codable {
    public let trackingId: String
    public let targetName: String
    public let targetType: TrackingTargetType
    public let currentLatitude: Double
    public let currentLongitude: Double
    public let destinationLatitude: Double?
    public let destinationLongitude: Double?
    public let geofenceRadius: Double?
    public let etaMinutes: Int?
    public let lastUpdated: String?
}
