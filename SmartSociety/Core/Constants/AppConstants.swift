import Foundation
import UIKit

enum AppConstants {
    static let appName = "SmartSociety"
    static let appVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0"
    static let buildNumber = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
    
    enum StorageKeys {
        static let currentUser = "kCurrentUser"
        static let authToken = "kAuthToken"
        static let apiKey = "kApiKey"
        static let selectedSociety = "kSelectedSociety"
        static let userSocietyList = "kUserSocietyList"
        static let isUserLoggedIn = "kIsUserLoggedIn"
        static let appLanguage = "kAppLanguage"
        static let fcmToken = "kFCMToken"
    }
    
    enum NotificationNames {
        static let userDidLogin = Notification.Name("kUserDidLoginNotification")
        static let userDidLogout = Notification.Name("kUserDidLogoutNotification")
        static let societyChanged = Notification.Name("kSocietyChangedNotification")
        static let newVisitorArrival = Notification.Name("kNewVisitorArrivalNotification")
        static let emergencySOSAlert = Notification.Name("kEmergencySOSAlertNotification")
        static let refreshDashboard = Notification.Name("kRefreshDashboardNotification")
    }
    
    enum Design {
        static let cornerRadius: CGFloat = 12.0
        static let buttonHeight: CGFloat = 50.0
        static let animationDuration: TimeInterval = 0.3
    }
}
