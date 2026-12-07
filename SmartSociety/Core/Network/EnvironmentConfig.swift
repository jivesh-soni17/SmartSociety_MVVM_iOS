import Foundation

enum AppEnvironment {
    /// Fully self-contained mode: auth runs against an on-device demo backend,
    /// so registration and OTP work without a live server.
    case demo
    case development
    case staging
    case production
}

final class EnvironmentConfig {
    static let shared = EnvironmentConfig()
    
    /// Switch this to `.production` once the real API host and paths are available.
    var currentEnvironment: AppEnvironment = .demo
    
    var isDemoMode: Bool {
        return currentEnvironment == .demo
    }
    
    var baseURL: String {
        switch currentEnvironment {
        case .demo, .production:
            return "https://app.myassociation.app/"
        case .development:
            return "https://devfostta.myassociation.app/"
        case .staging:
            return "https://master.myassociation.app/"
        }
    }
    
    var mainApiEncURL: String {
        return baseURL + "mainApiEnc/"
    }
    
    var commonApiEncURL: String {
        return baseURL + "commonApiEnc/"
    }
    
    var rawMainApiURL: String {
        return baseURL + "mainApi/"
    }
    
    private init() {}
}
