import Foundation
import AuthenticationServices

final class LoginViewModel: BaseViewModel {
    
    var onSignInSuccess: (() -> Void)?
    var onMultiSocietySelectionRequired: (([SocietyUnitModel]) -> Void)?
    
    // MARK: - Validation
    func validateMobile(mobile: String) -> String? {
        let trimmed = mobile.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            return "Please enter your mobile number."
        }
        if trimmed.filter({ $0.isNumber }).count < 10 {
            return "Please enter a valid 10-digit mobile number."
        }
        return nil
    }
    
    func validatePassword(password: String) -> String? {
        if password.isEmpty {
            return "Please enter your password."
        }
        if password.count < 6 {
            return "Password must be at least 6 characters."
        }
        return nil
    }
    
    // MARK: - Password Sign In
    func signIn(mobile: String, password: String) {
        if let validationError = validateMobile(mobile: mobile) {
            setState(.error(validationError))
            return
        }
        if let validationError = validatePassword(password: password) {
            setState(.error(validationError))
            return
        }
        
        let trimmedMobile = mobile.trimmingCharacters(in: .whitespacesAndNewlines)
        setState(.loading)
        
        let deviceToken = LocalStorage.shared.getPrimitive(forKey: AppConstants.StorageKeys.fcmToken) as? String ?? "sample_ios_fcm_token"
        
        AuthServiceProvider.current.signIn(mobile: trimmedMobile,
                                           password: password,
                                           deviceToken: deviceToken) { [weak self] result in
            guard let self = self else { return }
            
            switch result {
            case .success(let response):
                guard response.status == "200" || response.status == "1",
                      let user = response.user else {
                    self.setState(.error(response.message ?? "Sign in failed. Please try again."))
                    return
                }
                
                let societies = response.societyList ?? []
                SessionManager.shared.saveUserSession(user: user, societies: societies, apiKey: response.apiKey)
                self.setState(.success)
                
                if societies.count > 1 {
                    self.onMultiSocietySelectionRequired?(societies)
                } else {
                    self.onSignInSuccess?()
                }
                
            case .failure(let error):
                self.setState(.error(error.localizedDescription))
            }
        }
    }
    
    // MARK: - Apple Sign In Handler
    func handleAppleSignIn(authorization: ASAuthorization) {
        guard let appleIDCredential = authorization.credential as? ASAuthorizationAppleIDCredential else {
            setState(.error("Unable to obtain Apple ID credentials."))
            return
        }
        
        let fullName = [appleIDCredential.fullName?.givenName, appleIDCredential.fullName?.familyName]
            .compactMap { $0 }
            .joined(separator: " ")
        let email = appleIDCredential.email
        
        guard let identityTokenData = appleIDCredential.identityToken,
              let tokenString = String(data: identityTokenData, encoding: .utf8) else {
            setState(.error("Invalid Apple Identity Token."))
            return
        }
        
        performSocialLogin(provider: "apple",
                           token: tokenString,
                           email: email,
                           name: fullName.isEmpty ? nil : fullName)
    }
    
    // MARK: - Google Sign In Handler
    func handleGoogleSignIn(idToken: String, email: String?, name: String?) {
        performSocialLogin(provider: "google", token: idToken, email: email, name: name)
    }
    
    private func performSocialLogin(provider: String, token: String, email: String?, name: String?) {
        guard EnvironmentConfig.shared.isDemoMode == false else {
            setState(.error("Social sign-in needs a live backend. Please use mobile number and password in demo mode."))
            return
        }
        
        setState(.loading)
        
        let deviceToken = LocalStorage.shared.getPrimitive(forKey: AppConstants.StorageKeys.fcmToken) as? String ?? "sample_ios_fcm_token"
        let endpoint = AppAPIEndpoint.socialLogin(
            provider: provider,
            token: token,
            email: email,
            name: name,
            deviceToken: deviceToken
        )
        
        NetworkManager.shared.request(endpoint: endpoint, responseType: AuthSessionResponse.self) { [weak self] result in
            guard let self = self else { return }
            
            switch result {
            case .success(let response):
                guard response.status == "200" || response.status == "1",
                      let user = response.user else {
                    self.setState(.error(response.message ?? "\(provider.capitalized) authentication failed."))
                    return
                }
                
                let societies = response.societyList ?? []
                SessionManager.shared.saveUserSession(user: user, societies: societies, apiKey: response.apiKey)
                self.setState(.success)
                
                if societies.count > 1 {
                    self.onMultiSocietySelectionRequired?(societies)
                } else {
                    self.onSignInSuccess?()
                }
                
            case .failure(let error):
                self.setState(.error(error.localizedDescription))
            }
        }
    }
}
