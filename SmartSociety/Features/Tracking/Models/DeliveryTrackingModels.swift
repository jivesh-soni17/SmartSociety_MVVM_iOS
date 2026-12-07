import Foundation
import CoreLocation

enum DeliveryPartnerType: String, Codable {
    case swiggy = "swiggy"
    case zomato = "zomato"
    case uber = "uber"
    case ola = "ola"
    case blinkit = "blinkit"
    case zepto = "zepto"
    case amazon = "amazon"
    case generic = "courier"
    
    var displayName: String {
        switch self {
        case .swiggy: return "Swiggy"
        case .zomato: return "Zomato"
        case .uber: return "Uber Cab"
        case .ola: return "Ola Ride"
        case .blinkit: return "Blinkit"
        case .zepto: return "Zepto"
        case .amazon: return "Amazon Fresh"
        case .generic: return "Express Delivery"
        }
    }
    
    var brandColorHex: String {
        switch self {
        case .swiggy: return "#FC8019"
        case .zomato: return "#CB202D"
        case .uber: return "#000000"
        case .ola: return "#3CB371"
        case .blinkit: return "#F8CB46"
        case .zepto: return "#5C13D1"
        case .amazon: return "#FF9900"
        case .generic: return "#2563EB"
        }
    }
    
    var systemIcon: String {
        switch self {
        case .swiggy, .zomato, .blinkit, .zepto: return "takeoutbag.and.cup.and.straw.fill"
        case .uber, .ola: return "car.fill"
        case .amazon, .generic: return "shippingbox.fill"
        }
    }
}

enum DeliveryGateStatus: String, Codable {
    case onTheWay = "on_the_way"
    case reachedMainGate = "at_gate"
    case gateApproved = "gate_approved"
    case completed = "delivered"
    
    var statusTitle: String {
        switch self {
        case .onTheWay: return "On the way to Society"
        case .reachedMainGate: return "Arrived at Main Gate"
        case .gateApproved: return "Gate Pass Approved"
        case .completed: return "Delivered at Doorstep"
        }
    }
}

struct LatLngCoordinate: Codable {
    let latitude: Double
    let longitude: Double
    
    var clLocationCoordinate2D: CLLocationCoordinate2D {
        return CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}

struct DeliveryOrderModel: Codable {
    let orderId: String
    let partnerType: DeliveryPartnerType
    let orderDescription: String
    let driverName: String
    let driverPhone: String
    let driverRating: Double?
    let vehicleNumber: String?
    let etaMinutes: Int
    let gateOTP: String
    var gateStatus: DeliveryGateStatus
    let driverCurrentLocation: LatLngCoordinate
    let societyGateLocation: LatLngCoordinate
    let destinationTowerLocation: LatLngCoordinate
    let routePolylineCoordinates: [LatLngCoordinate]?
    
    enum CodingKeys: String, CodingKey {
        case orderId = "order_id"
        case partnerType = "partner_type"
        case orderDescription = "order_desc"
        case driverName = "driver_name"
        case driverPhone = "driver_phone"
        case driverRating = "driver_rating"
        case vehicleNumber = "vehicle_number"
        case etaMinutes = "eta_minutes"
        case gateOTP = "gate_otp"
        case gateStatus = "gate_status"
        case driverCurrentLocation = "driver_location"
        case societyGateLocation = "gate_location"
        case destinationTowerLocation = "tower_location"
        case routePolylineCoordinates = "route_coords"
    }
}

struct ActiveDeliveriesResponse: Codable {
    let status: String?
    let message: String?
    let deliveries: [DeliveryOrderModel]?
    
    enum CodingKeys: String, CodingKey {
        case status
        case message
        case deliveries = "delivery_list"
    }
}
