import Foundation

final class RegistrationViewModel: BaseViewModel {
    
    let prefilledMobile: String
    let countryCode: String
    
    /// Fired once the account has been created and the user can sign in.
    var onRegistrationSuccess: ((_ mobile: String) -> Void)?
    
    init(prefilledMobile: String, countryCode: String = "+91") {
        self.prefilledMobile = prefilledMobile
        self.countryCode = countryCode
        super.init()
    }
    
    // MARK: - Validation
    func validate(fullName: String,
                  mobile: String,
                  email: String,
                  password: String,
                  confirmPassword: String) -> String? {
        let name = fullName.trimmingCharacters(in: .whitespacesAndNewlines)
        let digits = mobile.filter { $0.isNumber }
        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if name.count < 3 {
            return "Please enter your full name."
        }
        if digits.count < 10 {
            return "Please enter a valid 10-digit mobile number."
        }
        if !trimmedEmail.isEmpty {
            let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
            if !NSPredicate(format: "SELF MATCHES %@", emailRegex).evaluate(with: trimmedEmail) {
                return "Please enter a valid email address."
            }
        }
        if password.count < 6 {
            return "Password must be at least 6 characters."
        }
        if password != confirmPassword {
            return "Passwords do not match."
        }
        return nil
    }
    
    // MARK: - Registration
    func register(fullName: String,
                  mobile: String,
                  email: String,
                  password: String,
                  confirmPassword: String) {
        if let validationError = validate(fullName: fullName,
                                          mobile: mobile,
                                          email: email,
                                          password: password,
                                          confirmPassword: confirmPassword) {
            setState(.error(validationError))
            return
        }
        
        let trimmedMobile = mobile.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        
        let request = RegistrationRequest(
            fullName: fullName.trimmingCharacters(in: .whitespacesAndNewlines),
            mobile: trimmedMobile,
            countryCode: countryCode,
            email: trimmedEmail.isEmpty ? nil : trimmedEmail,
            password: password
        )
        
        setState(.loading)
        
        AuthServiceProvider.current.register(request) { [weak self] result in
            guard let self = self else { return }
            
            switch result {
            case .success:
                self.setState(.success)
                self.onRegistrationSuccess?(trimmedMobile)
            case .failure(let error):
                self.setState(.error(error.localizedDescription))
            }
        }
    }
}
