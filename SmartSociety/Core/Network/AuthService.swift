import Foundation
import CryptoKit

// MARK: - Auth Contracts

/// Session payload returned after a successful sign-in.
typealias AuthSessionResponse = OTPVerifyResponse

/// Everything the backend needs to create a new resident account.
struct RegistrationRequest {
    let fullName: String
    let mobile: String
    let countryCode: String
    let email: String?
    let password: String
}

protocol AuthServicing: AnyObject {
    /// Password based sign-in.
    func signIn(mobile: String,
                password: String,
                deviceToken: String,
                completion: @escaping (Result<AuthSessionResponse, NetworkError>) -> Void)
    
    /// Creates the account. Success means the user can now sign in with their password.
    func register(_ request: RegistrationRequest,
                  completion: @escaping (Result<Void, NetworkError>) -> Void)
    
    /// Forgot-password step 1: dispatch a verification code to the registered mobile number.
    /// The returned string is the code itself and is only populated in demo mode.
    func sendPasswordResetOTP(mobile: String,
                              countryCode: String,
                              completion: @escaping (Result<String?, NetworkError>) -> Void)
    
    /// Forgot-password step 2: confirm the code before allowing a new password.
    func verifyPasswordResetOTP(mobile: String,
                                otp: String,
                                completion: @escaping (Result<Void, NetworkError>) -> Void)
    
    /// Forgot-password step 3: store the new password.
    func resetPassword(mobile: String,
                       otp: String,
                       newPassword: String,
                       completion: @escaping (Result<Void, NetworkError>) -> Void)
}

/// Resolves the auth backend for the active environment.
enum AuthServiceProvider {
    static var current: AuthServicing {
        return EnvironmentConfig.shared.isDemoMode ? DemoAuthService.shared : LiveAuthService.shared
    }
}

// MARK: - Live Backend

final class LiveAuthService: AuthServicing {
    static let shared = LiveAuthService()
    private init() {}
    
    func signIn(mobile: String,
                password: String,
                deviceToken: String,
                completion: @escaping (Result<AuthSessionResponse, NetworkError>) -> Void) {
        let endpoint = AppAPIEndpoint.signIn(mobile: mobile, password: password, deviceToken: deviceToken)
        NetworkManager.shared.request(endpoint: endpoint, responseType: AuthSessionResponse.self, completion: completion)
    }
    
    func register(_ request: RegistrationRequest,
                  completion: @escaping (Result<Void, NetworkError>) -> Void) {
        NetworkManager.shared.request(endpoint: AppAPIEndpoint.register(request: request),
                                      responseType: RegisterResponse.self) { result in
            switch result {
            case .success(let response):
                if response.isSuccess {
                    completion(.success(()))
                } else {
                    completion(.failure(.requestFailed(response.message ?? "Registration failed. Please try again.")))
                }
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    
    func sendPasswordResetOTP(mobile: String,
                              countryCode: String,
                              completion: @escaping (Result<String?, NetworkError>) -> Void) {
        let endpoint = AppAPIEndpoint.sendPasswordResetOTP(mobile: mobile, countryCode: countryCode)
        NetworkManager.shared.request(endpoint: endpoint, responseType: LoginResponse.self) { result in
            switch result {
            case .success(let response):
                if response.requiresRegistration {
                    completion(.failure(.requestFailed("This mobile number is not registered.")))
                } else if response.isSuccess {
                    completion(.success(nil))
                } else {
                    completion(.failure(.requestFailed(response.message ?? "Failed to send verification code.")))
                }
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    
    func verifyPasswordResetOTP(mobile: String,
                                otp: String,
                                completion: @escaping (Result<Void, NetworkError>) -> Void) {
        let endpoint = AppAPIEndpoint.verifyPasswordResetOTP(mobile: mobile, otp: otp)
        NetworkManager.shared.request(endpoint: endpoint, responseType: RegisterResponse.self) { result in
            switch result {
            case .success(let response):
                if response.isSuccess {
                    completion(.success(()))
                } else {
                    completion(.failure(.requestFailed(response.message ?? "Incorrect verification code.")))
                }
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    
    func resetPassword(mobile: String,
                       otp: String,
                       newPassword: String,
                       completion: @escaping (Result<Void, NetworkError>) -> Void) {
        let endpoint = AppAPIEndpoint.resetPassword(mobile: mobile, otp: otp, newPassword: newPassword)
        NetworkManager.shared.request(endpoint: endpoint, responseType: RegisterResponse.self) { result in
            switch result {
            case .success(let response):
                if response.isSuccess {
                    completion(.success(()))
                } else {
                    completion(.failure(.requestFailed(response.message ?? "Could not update password.")))
                }
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
}

// MARK: - Demo Backend (on-device, no server required)

/// Self-contained stand-in for the auth API so registration, password sign-in and
/// OTP based password recovery all work in a demo build. Data persists between launches.
final class DemoAuthService: AuthServicing {
    static let shared = DemoAuthService()
    
    private struct DemoAccount: Codable {
        let userId: String
        var fullName: String
        var mobile: String
        var email: String?
        var passwordHash: String
        var societyName: String
        var blockName: String?
        var unitName: String
    }
    
    private struct PendingOTP: Codable {
        let code: String
        let createdAt: Date
    }
    
    private enum Keys {
        static let accounts = "kDemoAuthAccounts"
        static let pendingOTPs = "kDemoAuthResetOTPs"
        static let didSeed = "kDemoAuthDidSeedV2"
    }
    
    /// Simulated round-trip so loaders behave like a real network call.
    private let simulatedLatency: TimeInterval = 0.7
    private let otpValidity: TimeInterval = 300
    
    private init() {
        seedDemoAccountIfNeeded()
    }
    
    // MARK: Sign In
    
    func signIn(mobile: String,
                password: String,
                deviceToken: String,
                completion: @escaping (Result<AuthSessionResponse, NetworkError>) -> Void) {
        let key = Self.mobileKey(mobile)
        
        respond { [weak self] in
            guard let self = self else { return }
            
            guard let account = self.accounts()[key] else {
                completion(.failure(.requestFailed("This mobile number is not registered. Please register first.")))
                return
            }
            guard account.passwordHash == Self.hash(password) else {
                completion(.failure(.requestFailed("Incorrect password. Please try again or reset it.")))
                return
            }
            
            completion(.success(AuthSessionResponse(
                status: "200",
                message: "Signed in successfully.",
                apiKey: "demo_api_key_\(account.userId)",
                user: Self.user(for: account),
                societyList: [Self.society(for: account)]
            )))
        }
    }
    
    // MARK: Registration
    
    func register(_ request: RegistrationRequest,
                  completion: @escaping (Result<Void, NetworkError>) -> Void) {
        let key = Self.mobileKey(request.mobile)
        
        respond { [weak self] in
            guard let self = self else { return }
            
            var stored = self.accounts()
            guard stored[key] == nil else {
                completion(.failure(.requestFailed("This mobile number is already registered. Please sign in instead.")))
                return
            }
            
            let account = DemoAccount(
                userId: "demo_\(key)",
                fullName: request.fullName,
                mobile: request.mobile,
                email: request.email,
                passwordHash: Self.hash(request.password),
                societyName: "Shilp Residency",
                blockName: "A",
                unitName: "A-101"
            )
            
            stored[key] = account
            self.save(accounts: stored)
            completion(.success(()))
        }
    }
    
    // MARK: Password Recovery
    
    func sendPasswordResetOTP(mobile: String,
                              countryCode: String,
                              completion: @escaping (Result<String?, NetworkError>) -> Void) {
        let key = Self.mobileKey(mobile)
        
        respond { [weak self] in
            guard let self = self else { return }
            
            guard self.accounts()[key] != nil else {
                completion(.failure(.requestFailed("This mobile number is not registered.")))
                return
            }
            let code = self.issueOTP(forKey: key)
            completion(.success(code))
        }
    }
    
    func verifyPasswordResetOTP(mobile: String,
                                otp: String,
                                completion: @escaping (Result<Void, NetworkError>) -> Void) {
        let key = Self.mobileKey(mobile)
        
        respond { [weak self] in
            guard let self = self else { return }
            if let error = self.validationError(forKey: key, otp: otp) {
                completion(.failure(error))
                return
            }
            completion(.success(()))
        }
    }
    
    func resetPassword(mobile: String,
                       otp: String,
                       newPassword: String,
                       completion: @escaping (Result<Void, NetworkError>) -> Void) {
        let key = Self.mobileKey(mobile)
        
        respond { [weak self] in
            guard let self = self else { return }
            
            if let error = self.validationError(forKey: key, otp: otp) {
                completion(.failure(error))
                return
            }
            
            var stored = self.accounts()
            guard var account = stored[key] else {
                completion(.failure(.requestFailed("This mobile number is not registered.")))
                return
            }
            
            account.passwordHash = Self.hash(newPassword)
            stored[key] = account
            self.save(accounts: stored)
            self.clearOTP(forKey: key)
            
            completion(.success(()))
        }
    }
    
    // MARK: Demo helpers
    
    func isRegistered(mobile: String) -> Bool {
        return accounts()[Self.mobileKey(mobile)] != nil
    }
    
    // MARK: Private
    
    private func respond(_ work: @escaping () -> Void) {
        DispatchQueue.main.asyncAfter(deadline: .now() + simulatedLatency, execute: work)
    }
    
    private func validationError(forKey key: String, otp: String) -> NetworkError? {
        guard let pending = pendingOTPs()[key] else {
            return .requestFailed("No active verification code. Please request a new one.")
        }
        guard Date().timeIntervalSince(pending.createdAt) <= otpValidity else {
            clearOTP(forKey: key)
            return .requestFailed("This verification code has expired. Please resend.")
        }
        guard pending.code == otp else {
            return .requestFailed("Incorrect verification code. Please try again.")
        }
        return nil
    }
    
    private static func mobileKey(_ mobile: String) -> String {
        let digits = mobile.filter { $0.isNumber }
        return String(digits.suffix(10))
    }
    
    private static func hash(_ password: String) -> String {
        let data = Data(password.utf8)
        return SHA256.hash(data: data).compactMap { String(format: "%02x", $0) }.joined()
    }
    
    private func accounts() -> [String: DemoAccount] {
        return LocalStorage.shared.get(forKey: Keys.accounts, as: [String: DemoAccount].self) ?? [:]
    }
    
    private func save(accounts: [String: DemoAccount]) {
        LocalStorage.shared.set(accounts, forKey: Keys.accounts)
    }
    
    private func pendingOTPs() -> [String: PendingOTP] {
        return LocalStorage.shared.get(forKey: Keys.pendingOTPs, as: [String: PendingOTP].self) ?? [:]
    }
    
    private func issueOTP(forKey key: String) -> String {
        let code = String(format: "%06d", Int.random(in: 0...999_999))
        var pending = pendingOTPs()
        pending[key] = PendingOTP(code: code, createdAt: Date())
        LocalStorage.shared.set(pending, forKey: Keys.pendingOTPs)
        
        #if DEBUG
        print("📲 [Demo Reset OTP] \(key) → \(code)")
        #endif
        return code
    }
    
    private func clearOTP(forKey key: String) {
        var pending = pendingOTPs()
        pending.removeValue(forKey: key)
        LocalStorage.shared.set(pending, forKey: Keys.pendingOTPs)
    }
    
    /// Ships one ready-to-use account so sign-in can be demonstrated without registering first.
    /// Credentials: 9876543210 / demo@123
    private func seedDemoAccountIfNeeded() {
        guard LocalStorage.shared.getBool(forKey: Keys.didSeed) == false else { return }
        
        let seeded = DemoAccount(
            userId: "demo_9876543210",
            fullName: "Demo Resident",
            mobile: "9876543210",
            email: "demo.resident@smartsociety.app",
            passwordHash: Self.hash("demo@123"),
            societyName: "Shilp Residency",
            blockName: "A",
            unitName: "A-101"
        )
        
        var stored = accounts()
        stored["9876543210"] = seeded
        save(accounts: stored)
        
        LocalStorage.shared.setPrimitive(true, forKey: Keys.didSeed)
    }
    
    private static func society(for account: DemoAccount) -> SocietyUnitModel {
        return SocietyUnitModel(
            societyId: "demo_society_1",
            societyName: account.societyName,
            societyAddress: "Demo Address, Ahmedabad",
            unitId: "demo_unit_\(account.userId)",
            unitName: account.unitName,
            blockName: account.blockName,
            userType: "resident",
            userStatus: "active",
            societyLogo: nil
        )
    }
    
    private static func user(for account: DemoAccount) -> UserModel {
        return UserModel(
            userId: account.userId,
            userName: account.fullName,
            userMobile: account.mobile,
            userEmail: account.email,
            userProfilePic: nil,
            userType: "resident",
            userEmploymentType: nil,
            societyId: "demo_society_1",
            societyName: account.societyName,
            unitId: "demo_unit_\(account.userId)",
            unitName: account.unitName,
            blockName: account.blockName,
            userStatus: "active"
        )
    }
}
