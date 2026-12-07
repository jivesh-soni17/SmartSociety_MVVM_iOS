import Foundation
import Alamofire

enum HTTPMethodType {
    case get
    case post
    case put
    case delete
    
    var alamofireMethod: HTTPMethod {
        switch self {
        case .get: return .get
        case .post: return .post
        case .put: return .put
        case .delete: return .delete
        }
    }
}

protocol APIEndpointProtocol {
    var path: String { get }
    var method: HTTPMethodType { get }
    var parameters: [String: Any]? { get }
    var headers: [String: String]? { get }
    var isEncrypted: Bool { get }
    var customBaseURL: String? { get }
}

enum AppAPIEndpoint: APIEndpointProtocol {
    // Auth Endpoints
    case login(mobile: String, countryCode: String)
    case loginEmail(email: String)
    case signIn(mobile: String, password: String, deviceToken: String)
    case checkRegistration(mobile: String, countryCode: String)
    case register(request: RegistrationRequest)
    case sendPasswordResetOTP(mobile: String, countryCode: String)
    case verifyPasswordResetOTP(mobile: String, otp: String)
    case resetPassword(mobile: String, otp: String, newPassword: String)
    case verifyOTP(mobile: String, otp: String, deviceToken: String)
    case verifyEmailOTP(email: String, otp: String, deviceToken: String)
    case socialLogin(provider: String, token: String, email: String?, name: String?, deviceToken: String)
    case getUserSocieties(userId: String)
    
    // Dashboard Endpoints
    case getDashboard(societyId: String, unitId: String, userId: String)
    
    // Visitor Endpoints
    case getVisitors(societyId: String, unitId: String, page: Int)
    case approveVisitor(visitorId: String, status: String, comment: String?)
    case createPreApprovedPass(societyId: String, unitId: String, visitorName: String, phone: String, type: String, validDate: String)
    
    // Live Deliveries & Cabs (Swiggy/Zomato/Uber/Ola)
    case getLiveDeliveries(societyId: String, unitId: String)
    case updateDeliveryGateStatus(deliveryId: String, status: String, otp: String?)
    
    // Amazon & Parcel Management Hub
    case getParcels(societyId: String, unitId: String)
    case preApproveParcel(societyId: String, unitId: String, courierCompany: String, trackingNumber: String?, expectedDate: String)
    
    // Billing Endpoints
    case getBills(societyId: String, unitId: String)
    case createPaymentOrder(billId: String, amount: Double, userId: String)
    
    // Complaints Endpoints
    case getComplaints(societyId: String, unitId: String)
    case addComplaint(societyId: String, unitId: String, categoryId: String, title: String, description: String)
    case rateTechnician(complaintId: String, rating: Double, review: String)
    
    // SOS Endpoints
    case triggerSOS(societyId: String, unitId: String, userId: String, emergencyType: String, latitude: Double?, longitude: Double?)
    
    // Timeline Feed Endpoints
    case getTimelinePosts(societyId: String, page: Int)
    case likePost(postId: String, userId: String)
    case addComment(postId: String, userId: String, commentText: String)
    
    // Facilities Endpoints
    case getFacilities(societyId: String)
    case bookFacility(facilityId: String, societyId: String, unitId: String, date: String, slotId: String)
    
    // Biometric & Tracking Endpoints
    case verifyFaceAttendance(userId: String, societyId: String, faceBase64: String, punchType: String)
    case updateLiveLocation(userId: String, societyId: String, latitude: Double, longitude: Double, speed: Double?)
    
    var path: String {
        switch self {
        case .login, .loginEmail, .signIn, .checkRegistration, .register,
             .sendPasswordResetOTP, .verifyPasswordResetOTP, .resetPassword,
             .verifyOTP, .verifyEmailOTP, .socialLogin, .getUserSocieties:
            return "commonApiEnc/"
        default:
            return "mainApiEnc/"
        }
    }
    
    var method: HTTPMethodType {
        return .post
    }
    
    var isEncrypted: Bool {
        return true
    }
    
    var customBaseURL: String? {
        return nil
    }
    
    var headers: [String: String]? {
        var h: [String: String] = [
            APIConstants.Headers.contentType: "application/x-www-form-urlencoded",
            APIConstants.Headers.platform: "iOS",
            APIConstants.Headers.appVersion: AppConstants.appVersion
        ]
        if let apiKey = LocalStorage.shared.get(forKey: AppConstants.StorageKeys.apiKey, as: String.self) {
            h[APIConstants.Headers.apiKey] = apiKey
        }
        return h
    }
    
    var parameters: [String: Any]? {
        var params: [String: Any] = [:]
        
        switch self {
        case .login(let mobile, let countryCode):
            params["action"] = APIConstants.Actions.login
            params["user_mobile"] = mobile
            params["country_code"] = countryCode
            
        case .loginEmail(let email):
            params["action"] = APIConstants.Actions.loginEmail
            params["user_email"] = email
            
        case .signIn(let mobile, let password, let deviceToken):
            params["action"] = APIConstants.Actions.signIn
            params["user_mobile"] = mobile
            params["user_password"] = password
            params["device_token"] = deviceToken
            params["device_type"] = "ios"
            
        case .checkRegistration(let mobile, let countryCode):
            params["action"] = APIConstants.Actions.checkRegistration
            params["user_mobile"] = mobile
            params["country_code"] = countryCode
            
        case .register(let request):
            params["action"] = APIConstants.Actions.register
            params["user_name"] = request.fullName
            params["user_mobile"] = request.mobile
            params["country_code"] = request.countryCode
            if let email = request.email { params["user_email"] = email }
            params["user_password"] = request.password
            params["device_type"] = "ios"
            
        case .sendPasswordResetOTP(let mobile, let countryCode):
            params["action"] = APIConstants.Actions.sendPasswordResetOTP
            params["user_mobile"] = mobile
            params["country_code"] = countryCode
            
        case .verifyPasswordResetOTP(let mobile, let otp):
            params["action"] = APIConstants.Actions.verifyPasswordResetOTP
            params["user_mobile"] = mobile
            params["otp"] = otp
            
        case .resetPassword(let mobile, let otp, let newPassword):
            params["action"] = APIConstants.Actions.resetPassword
            params["user_mobile"] = mobile
            params["otp"] = otp
            params["new_password"] = newPassword
            
        case .verifyOTP(let mobile, let otp, let deviceToken):
            params["action"] = APIConstants.Actions.verifyOTP
            params["user_mobile"] = mobile
            params["otp"] = otp
            params["device_token"] = deviceToken
            params["device_type"] = "ios"
            
        case .verifyEmailOTP(let email, let otp, let deviceToken):
            params["action"] = APIConstants.Actions.verifyEmailOTP
            params["user_email"] = email
            params["otp"] = otp
            params["device_token"] = deviceToken
            params["device_type"] = "ios"
            
        case .socialLogin(let provider, let token, let email, let name, let deviceToken):
            params["action"] = APIConstants.Actions.socialLogin
            params["auth_provider"] = provider
            params["auth_token"] = token
            if let email = email { params["user_email"] = email }
            if let name = name { params["user_name"] = name }
            params["device_token"] = deviceToken
            params["device_type"] = "ios"
            
        case .getLiveDeliveries(let societyId, let unitId):
            params["action"] = APIConstants.Actions.getDeliveries
            params["society_id"] = societyId
            params["unit_id"] = unitId
            
        case .updateDeliveryGateStatus(let deliveryId, let status, let otp):
            params["action"] = APIConstants.Actions.updateDeliveryGateStatus
            params["delivery_id"] = deliveryId
            params["gate_status"] = status
            if let otp = otp { params["gate_otp"] = otp }
            
        case .getParcels(let societyId, let unitId):
            params["action"] = APIConstants.Actions.getParcels
            params["society_id"] = societyId
            params["unit_id"] = unitId
            
        case .preApproveParcel(let societyId, let unitId, let courier, let tracking, let date):
            params["action"] = APIConstants.Actions.preApproveParcel
            params["society_id"] = societyId
            params["unit_id"] = unitId
            params["courier_company"] = courier
            if let tracking = tracking { params["tracking_number"] = tracking }
            params["expected_date"] = date
            
        case .getUserSocieties(let userId):
            params["action"] = APIConstants.Actions.getSocieties
            params["user_id"] = userId
            
        case .getDashboard(let societyId, let unitId, let userId):
            params["action"] = APIConstants.Actions.getDashboard
            params["society_id"] = societyId
            params["unit_id"] = unitId
            params["user_id"] = userId
            
        case .getVisitors(let societyId, let unitId, let page):
            params["action"] = APIConstants.Actions.getVisitors
            params["society_id"] = societyId
            params["unit_id"] = unitId
            params["page"] = page
            
        case .approveVisitor(let visitorId, let status, let comment):
            params["action"] = APIConstants.Actions.approveVisitor
            params["visitor_id"] = visitorId
            params["visitor_status"] = status
            if let comment = comment { params["comment"] = comment }
            
        case .createPreApprovedPass(let societyId, let unitId, let name, let phone, let type, let date):
            params["action"] = APIConstants.Actions.createPreApprovedPass
            params["society_id"] = societyId
            params["unit_id"] = unitId
            params["visitor_name"] = name
            params["visitor_mobile"] = phone
            params["visitor_type"] = type
            params["valid_date"] = date
            
        case .getBills(let societyId, let unitId):
            params["action"] = APIConstants.Actions.getBills
            params["society_id"] = societyId
            params["unit_id"] = unitId
            
        case .createPaymentOrder(let billId, let amount, let userId):
            params["action"] = APIConstants.Actions.createPaymentOrder
            params["bill_id"] = billId
            params["amount"] = amount
            params["user_id"] = userId
            
        case .getComplaints(let societyId, let unitId):
            params["action"] = APIConstants.Actions.getComplaints
            params["society_id"] = societyId
            params["unit_id"] = unitId
            
        case .addComplaint(let societyId, let unitId, let categoryId, let title, let description):
            params["action"] = APIConstants.Actions.addComplaint
            params["society_id"] = societyId
            params["unit_id"] = unitId
            params["complaint_category_id"] = categoryId
            params["complaint_title"] = title
            params["complaint_description"] = description
            
        case .rateTechnician(let complaintId, let rating, let review):
            params["action"] = APIConstants.Actions.rateTechnician
            params["complaint_id"] = complaintId
            params["rating"] = rating
            params["review"] = review
            
        case .triggerSOS(let societyId, let unitId, let userId, let type, let lat, let lon):
            params["action"] = APIConstants.Actions.triggerSOS
            params["society_id"] = societyId
            params["unit_id"] = unitId
            params["user_id"] = userId
            params["emergency_type"] = type
            if let lat = lat, let lon = lon {
                params["latitude"] = lat
                params["longitude"] = lon
            }
            
        case .getTimelinePosts(let societyId, let page):
            params["action"] = APIConstants.Actions.getTimelinePosts
            params["society_id"] = societyId
            params["page"] = page
            
        case .likePost(let postId, let userId):
            params["action"] = APIConstants.Actions.likePost
            params["post_id"] = postId
            params["user_id"] = userId
            
        case .addComment(let postId, let userId, let commentText):
            params["action"] = APIConstants.Actions.addComment
            params["post_id"] = postId
            params["user_id"] = userId
            params["comment"] = commentText
            
        case .getFacilities(let societyId):
            params["action"] = APIConstants.Actions.getFacilities
            params["society_id"] = societyId
            
        case .bookFacility(let facilityId, let societyId, let unitId, let date, let slotId):
            params["action"] = APIConstants.Actions.bookFacility
            params["facility_id"] = facilityId
            params["society_id"] = societyId
            params["unit_id"] = unitId
            params["booking_date"] = date
            params["slot_id"] = slotId
            
        case .verifyFaceAttendance(let userId, let societyId, let faceBase64, let punchType):
            params["action"] = "verify_face_attendance"
            params["user_id"] = userId
            params["society_id"] = societyId
            params["face_image_base64"] = faceBase64
            params["punch_type"] = punchType
            
        case .updateLiveLocation(let userId, let societyId, let latitude, let longitude, let speed):
            params["action"] = "update_live_location"
            params["user_id"] = userId
            params["society_id"] = societyId
            params["latitude"] = latitude
            params["longitude"] = longitude
            if let speed = speed { params["speed"] = speed }
        }
        
        return params
    }
}
