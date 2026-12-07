import Foundation

final class ResetPasswordViewModel: BaseViewModel {
    
    let mobile: String
    private let verifiedOTP: String
    
    var onPasswordResetSuccess: ((_ mobile: String) -> Void)?
    
    init(mobile: String, verifiedOTP: String) {
        self.mobile = mobile
        self.verifiedOTP = verifiedOTP
        super.init()
    }
    
    func validate(newPassword: String, confirmPassword: String) -> String? {
        if newPassword.count < 6 {
            return "Password must be at least 6 characters."
        }
        if newPassword != confirmPassword {
            return "Passwords do not match."
        }
        return nil
    }
    
    func resetPassword(newPassword: String, confirmPassword: String) {
        if let validationError = validate(newPassword: newPassword, confirmPassword: confirmPassword) {
            setState(.error(validationError))
            return
        }
        
        setState(.loading)
        
        AuthServiceProvider.current.resetPassword(mobile: mobile,
                                                 otp: verifiedOTP,
                                                 newPassword: newPassword) { [weak self] result in
            guard let self = self else { return }
            
            switch result {
            case .success:
                self.setState(.success)
                self.onPasswordResetSuccess?(self.mobile)
            case .failure(let error):
                self.setState(.error(error.localizedDescription))
            }
        }
    }
}
