import Foundation

struct LoginResponse: Codable {
    let status: String?
    let message: String?
    let userId: String?
    let userMobile: String?
    let isOtpSent: Bool?
    let isRegistered: Bool?
    let userList: [SocietyUnitModel]?
    
    enum CodingKeys: String, CodingKey {
        case status
        case message
        case userId = "user_id"
        case userMobile = "user_mobile"
        case isOtpSent = "is_otp_sent"
        case isRegistered = "is_registered"
        case userList = "user_list"
    }
    
    var isSuccess: Bool {
        return status == "200" || status == "1"
    }
    
    /// True when the backend reports that the identifier has no account yet,
    /// so the user must complete registration before an OTP can be delivered.
    var requiresRegistration: Bool {
        if let isRegistered = isRegistered {
            return isRegistered == false
        }
        if status == "404" || status == "204" {
            return true
        }
        guard let message = message?.lowercased() else { return false }
        return message.contains("not registered")
            || message.contains("not found")
            || message.contains("no user")
            || message.contains("unregistered")
    }
}

struct RegisterResponse: Codable {
    let status: String?
    let message: String?
    let userId: String?
    let isOtpSent: Bool?
    
    enum CodingKeys: String, CodingKey {
        case status
        case message
        case userId = "user_id"
        case isOtpSent = "is_otp_sent"
    }
    
    var isSuccess: Bool {
        return status == "200" || status == "1"
    }
}

struct OTPVerifyResponse: Codable {
    let status: String?
    let message: String?
    let apiKey: String?
    let user: UserModel?
    let societyList: [SocietyUnitModel]?
    
    enum CodingKeys: String, CodingKey {
        case status
        case message
        case apiKey = "api_key"
        case user = "user_data"
        case societyList = "society_units"
    }
}
