import Foundation

enum APIConstants {
    // Service Action Names
    enum Actions {
        static let login = "user_login_new"
        static let signIn = "user_signin_password"
        static let checkRegistration = "check_user_registration"
        static let register = "user_registration"
        static let sendPasswordResetOTP = "send_password_reset_otp"
        static let verifyPasswordResetOTP = "verify_password_reset_otp"
        static let resetPassword = "reset_user_password"
        static let verifyOTP = "verify_otp_new"
        static let getSocieties = "get_user_societies"
        static let getDashboard = "get_dashboard_data"
        static let getVisitors = "get_visitor_list"
        static let approveVisitor = "update_visitor_status"
        static let createPreApprovedPass = "add_expected_visitor"
        static let getBills = "get_maintenance_bills"
        static let createPaymentOrder = "create_payment_order"
        static let verifyPayment = "verify_payment_status"
        static let getComplaints = "get_complaints"
        static let addComplaint = "add_new_complaint"
        static let rateTechnician = "rate_technician"
        static let triggerSOS = "send_emergency_alert"
        static let getTimelinePosts = "get_timeline_feed"
        static let likePost = "like_timeline_post"
        static let addComment = "add_timeline_comment"
        static let getFacilities = "get_facility_list"
        static let bookFacility = "book_facility_slot"
        static let loginEmail = "user_login_email"
        static let verifyEmailOTP = "verify_email_otp"
        static let socialLogin = "social_login"
        static let getDeliveries = "get_active_deliveries"
        static let updateDeliveryGateStatus = "update_delivery_gate_status"
        static let getParcels = "get_parcel_list"
        static let preApproveParcel = "pre_approve_parcel"
    }
    
    // Header Keys
    enum Headers {
        static let apiKey = "key"
        static let authorization = "Authorization"
        static let contentType = "Content-Type"
        static let appVersion = "App-Version"
        static let platform = "Platform"
    }
}
