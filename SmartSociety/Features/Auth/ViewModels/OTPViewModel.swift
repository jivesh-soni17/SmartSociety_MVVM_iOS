import Foundation

/// Verifies the password-reset code sent to a registered mobile number.
final class OTPViewModel: BaseViewModel {
    
    let mobile: String
    let countryCode: String
    
    /// Fired when the code is confirmed, carrying the code forward to the reset step.
    var onOTPVerified: ((_ mobile: String, _ verifiedOTP: String) -> Void)?
    
    init(mobile: String, countryCode: String = "+91") {
        self.mobile = mobile
        self.countryCode = countryCode
        super.init()
    }
    
    func verifyOTP(otp: String) {
        let trimmedOtp = otp.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmedOtp.count == 6 else {
            setState(.error("Please enter the complete 6-digit verification code."))
            return
        }
        
        setState(.loading)
        
        AuthServiceProvider.current.verifyPasswordResetOTP(mobile: mobile, otp: trimmedOtp) { [weak self] result in
            guard let self = self else { return }
            
            switch result {
            case .success:
                self.setState(.success)
                self.onOTPVerified?(self.mobile, trimmedOtp)
            case .failure(let error):
                self.setState(.error(error.localizedDescription))
            }
        }
    }
    
    func resendOTP(completion: @escaping (_ success: Bool, _ demoOTP: String?) -> Void) {
        setState(.loading)
        
        AuthServiceProvider.current.sendPasswordResetOTP(mobile: mobile,
                                                        countryCode: countryCode) { [weak self] result in
            guard let self = self else { return }
            
            switch result {
            case .success(let demoOTP):
                self.setState(.success)
                completion(true, demoOTP)
            case .failure(let error):
                self.setState(.error(error.localizedDescription))
                completion(false, nil)
            }
        }
    }
}
