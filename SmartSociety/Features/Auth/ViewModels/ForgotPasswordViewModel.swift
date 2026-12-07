import Foundation

final class ForgotPasswordViewModel: BaseViewModel {
    
    let prefilledMobile: String
    let countryCode: String
    
    /// Fired when the reset code has been dispatched. `demoOTP` is only set in demo mode.
    var onResetOTPSent: ((_ mobile: String, _ demoOTP: String?) -> Void)?
    
    init(prefilledMobile: String, countryCode: String = "+91") {
        self.prefilledMobile = prefilledMobile
        self.countryCode = countryCode
        super.init()
    }
    
    func validateMobile(_ mobile: String) -> String? {
        let digits = mobile.filter { $0.isNumber }
        if digits.isEmpty {
            return "Please enter your registered mobile number."
        }
        if digits.count < 10 {
            return "Please enter a valid 10-digit mobile number."
        }
        return nil
    }
    
    func sendResetOTP(mobile: String) {
        if let validationError = validateMobile(mobile) {
            setState(.error(validationError))
            return
        }
        
        let trimmedMobile = mobile.trimmingCharacters(in: .whitespacesAndNewlines)
        setState(.loading)
        
        AuthServiceProvider.current.sendPasswordResetOTP(mobile: trimmedMobile,
                                                        countryCode: countryCode) { [weak self] result in
            guard let self = self else { return }
            
            switch result {
            case .success(let demoOTP):
                self.setState(.success)
                self.onResetOTPSent?(trimmedMobile, demoOTP)
            case .failure(let error):
                self.setState(.error(error.localizedDescription))
            }
        }
    }
}
