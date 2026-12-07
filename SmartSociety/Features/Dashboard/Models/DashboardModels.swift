import Foundation

enum DashboardMenuAction: String, Codable {
    case visitors = "visitors"
    case bills = "bills"
    case chat = "chat"
    case sos = "sos"
    case faceAttendance = "face_attendance"
    case tracking = "tracking"
    case liveDeliveries = "live_deliveries"
    case amazonParcels = "parcels"
    case complaints = "complaints"
    case timeline = "timeline"
    case facilities = "facilities"
    case noticeBoard = "notices"
    case directory = "directory"
    case unknown = "unknown"
    
    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let raw = try container.decode(String.self)
        self = DashboardMenuAction(rawValue: raw.lowercased()) ?? .unknown
    }
}

struct DashboardMenuItem: Codable {
    let menuId: String
    let menuTitle: String
    let menuIconUrl: String?
    let systemIconName: String?
    let actionKey: DashboardMenuAction
    let badgeCount: Int?
    
    enum CodingKeys: String, CodingKey {
        case menuId = "menu_id"
        case menuTitle = "menu_title"
        case menuIconUrl = "menu_icon"
        case systemIconName = "system_icon"
        case actionKey = "menu_action"
        case badgeCount = "badge_count"
    }
}

struct BannerSliderItem: Codable {
    let sliderId: String
    let bannerImageUrl: String
    let targetUrl: String?
    let title: String?
    
    enum CodingKeys: String, CodingKey {
        case sliderId = "slider_id"
        case bannerImageUrl = "slider_image"
        case targetUrl = "slider_url"
        case title = "slider_title"
    }
}

struct DashboardResponse: Codable {
    let status: String?
    let message: String?
    let banners: [BannerSliderItem]?
    let menuGrid: [DashboardMenuItem]?
    let emergencyContacts: [String]?
    let pendingVisitorCount: Int?
    let unpaidBillAmount: Double?
    
    enum CodingKeys: String, CodingKey {
        case status
        case message
        case banners = "slider_list"
        case menuGrid = "menu_list"
        case emergencyContacts = "emergency_numbers"
        case pendingVisitorCount = "pending_visitors"
        case unpaidBillAmount = "unpaid_bills"
    }
}
