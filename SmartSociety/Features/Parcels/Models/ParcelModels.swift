import Foundation

enum ParcelCourierCompany: String, Codable {
    case amazon = "amazon"
    case flipkart = "flipkart"
    case myntra = "myntra"
    case bluedart = "bluedart"
    case delhivery = "delhivery"
    case dhl = "dhl"
    case other = "courier"
    
    var companyName: String {
        switch self {
        case .amazon: return "Amazon Logistics"
        case .flipkart: return "Flipkart EKART"
        case .myntra: return "Myntra Logistics"
        case .bluedart: return "Blue Dart Express"
        case .delhivery: return "Delhivery"
        case .dhl: return "DHL Express"
        case .other: return "Courier Service"
        }
    }
    
    var brandColorHex: String {
        switch self {
        case .amazon: return "#FF9900"
        case .flipkart: return "#2874F0"
        case .myntra: return "#FF3F6C"
        case .bluedart: return "#002B49"
        case .delhivery: return "#E81B24"
        case .dhl: return "#D40511"
        case .other: return "#4F46E5"
        }
    }
}

enum ParcelStatus: String, Codable {
    case expected = "expected"
    case arrivedAtGuard = "at_guard"
    case inDigitalLocker = "in_locker"
    case collected = "collected"
    
    var displayTitle: String {
        switch self {
        case .expected: return "Expected Today"
        case .arrivedAtGuard: return "Held at Society Gate"
        case .inDigitalLocker: return "Placed in Smart Locker"
        case .collected: return "Collected by Resident"
        }
    }
}

struct ParcelItemModel: Codable {
    let parcelId: String
    let courierCompany: ParcelCourierCompany
    let trackingNumber: String
    let senderDescription: String
    let arrivalDate: String
    let lockerNumber: String?
    let lockerPickupPIN: String?
    var status: ParcelStatus
    let guardReceivedTime: String?
    
    enum CodingKeys: String, CodingKey {
        case parcelId = "parcel_id"
        case courierCompany = "courier"
        case trackingNumber = "tracking_no"
        case senderDescription = "description"
        case arrivalDate = "arrival_date"
        case lockerNumber = "locker_no"
        case lockerPickupPIN = "pickup_pin"
        case status
        case guardReceivedTime = "received_time"
    }
}

struct ParcelListResponse: Codable {
    let status: String?
    let message: String?
    let parcels: [ParcelItemModel]?
    
    enum CodingKeys: String, CodingKey {
        case status
        case message
        case parcels = "parcel_list"
    }
}
