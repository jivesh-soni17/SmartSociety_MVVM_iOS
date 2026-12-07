import Foundation

enum VisitorStatus: String, Codable {
    case pending = "0"
    case approved = "1"
    case rejected = "2"
    case entered = "3"
    case exited = "4"
    
    var title: String {
        switch self {
        case .pending: return "Pending Approval"
        case .approved: return "Approved"
        case .rejected: return "Denied"
        case .entered: return "In Society"
        case .exited: return "Exited"
        }
    }
}

enum VisitorType: String, Codable {
    case guest = "Guest"
    case delivery = "Delivery"
    case cab = "Cab"
    case visitingStaff = "Visiting Staff"
}

struct VisitorModel: Codable {
    let visitorId: String
    let visitorName: String
    let visitorMobile: String
    let visitorType: VisitorType
    let visitorStatus: VisitorStatus
    let vehicleNumber: String?
    let visitorPhotoUrl: String?
    let entryTime: String?
    let exitTime: String?
    let deliveryCompanyName: String? // Swiggy, Zomato, Amazon, Blinkit
    let guardName: String?
    
    enum CodingKeys: String, CodingKey {
        case visitorId = "visitor_id"
        case visitorName = "visitor_name"
        case visitorMobile = "visitor_mobile"
        case visitorType = "visitor_type"
        case visitorStatus = "visitor_status"
        case vehicleNumber = "vehicle_number"
        case visitorPhotoUrl = "visitor_photo"
        case entryTime = "entry_time"
        case exitTime = "exit_time"
        case deliveryCompanyName = "company_name"
        case guardName = "guard_name"
    }
}

struct VisitorListResponse: Codable {
    let status: String?
    let message: String?
    let visitors: [VisitorModel]?
    
    enum CodingKeys: String, CodingKey {
        case status
        case message
        case visitors = "visitor_list"
    }
}
