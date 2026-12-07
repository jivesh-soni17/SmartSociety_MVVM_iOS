import UIKit
import AuthenticationServices

final class LoginViewController: BaseViewController {
    
    private let viewModel = LoginViewModel()
    
    // MARK: - UI Components
    private let scrollView: UIScrollView = {
        let sv = UIScrollView()
        sv.showsVerticalScrollIndicator = false
        sv.keyboardDismissMode = .onDrag
        sv.translatesAutoresizingMaskIntoConstraints = false
        return sv
    }()
    
    private let contentView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let heroContainerView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let logoImageView: UIImageView = {
        let iv = UIImageView()
        let config = UIImage.SymbolConfiguration(pointSize: 44, weight: .bold)
        iv.image = UIImage(systemName: "building.2.crop.circle.fill", withConfiguration: config)
        iv.tintColor = .primaryBrand
        iv.contentMode = .scaleAspectFit
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()
    
    private let appNameLabel: UILabel = {
        let label = UILabel()
        label.text = "SmartSociety"
        label.font = .systemFont(ofSize: 28, weight: .heavy)
        label.textColor = .textPrimary
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let taglineLabel: UILabel = {
        let label = UILabel()
        label.text = "Living Made Smarter & Safer"
        label.font = .systemFont(ofSize: 14, weight: .medium)
        label.textColor = .textSecondary
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let formCardView: UIView = {
        let view = UIView()
        view.backgroundColor = .cardBackground
        view.makeCard(cornerRadius: 18)
        view.addBorder(color: .borderLight, width: 1.0)
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    // Mobile input
    private let mobileContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .secondarySystemBackground
        view.layer.cornerRadius = 12
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let countryCodeLabel: UILabel = {
        let label = UILabel()
        label.text = "🇮🇳 +91"
        label.font = .systemFont(ofSize: 15, weight: .semibold)
        label.textColor = .textPrimary
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let mobileTextField: UITextField = {
        let tf = UITextField()
        tf.placeholder = "Enter 10-digit mobile number"
        tf.keyboardType = .phonePad
        tf.textContentType = .telephoneNumber
        tf.font = .systemFont(ofSize: 15, weight: .medium)
        tf.textColor = .textPrimary
        tf.clearButtonMode = .whileEditing
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()
    
    // Password input
    private let passwordContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .secondarySystemBackground
        view.layer.cornerRadius = 12
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let lockIconImageView: UIImageView = {
        let iv = UIImageView(image: UIImage(systemName: "lock.fill"))
        iv.tintColor = .textSecondary
        iv.contentMode = .scaleAspectFit
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()
    
    private let passwordTextField: UITextField = {
        let tf = UITextField()
        tf.placeholder = "Enter your password"
        tf.isSecureTextEntry = true
        tf.textContentType = .password
        tf.autocapitalizationType = .none
        tf.autocorrectionType = .no
        tf.font = .systemFont(ofSize: 15, weight: .medium)
        tf.textColor = .textPrimary
        tf.returnKeyType = .done
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()
    
    private lazy var passwordVisibilityButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setImage(UIImage(systemName: "eye.slash.fill"), for: .normal)
        btn.tintColor = .textSecondary
        btn.accessibilityLabel = "Show password"
        btn.addTarget(self, action: #selector(didTapTogglePasswordVisibility), for: .touchUpInside)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
    
    private lazy var forgotPasswordButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle("Forgot Password?", for: .normal)
        btn.setTitleColor(.primaryBrand, for: .normal)
        btn.titleLabel?.font = .systemFont(ofSize: 13, weight: .semibold)
        btn.contentHorizontalAlignment = .trailing
        btn.addTarget(self, action: #selector(didTapForgotPassword), for: .touchUpInside)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
    
    private lazy var signInButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle("Sign In", for: .normal)
        btn.setTitleColor(.white, for: .normal)
        btn.titleLabel?.font = .systemFont(ofSize: 16, weight: .bold)
        btn.backgroundColor = .primaryBrand
        btn.layer.cornerRadius = 14
        btn.addTarget(self, action: #selector(didTapSignIn), for: .touchUpInside)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
    
    private lazy var registerNowButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle("Register Now", for: .normal)
        btn.setTitleColor(.primaryBrand, for: .normal)
        btn.titleLabel?.font = .systemFont(ofSize: 16, weight: .bold)
        btn.backgroundColor = .cardBackground
        btn.layer.cornerRadius = 14
        btn.addBorder(color: .primaryBrand, width: 1.5)
        btn.addTarget(self, action: #selector(didTapRegisterNow), for: .touchUpInside)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
    
    private let newUserLabel: UILabel = {
        let label = UILabel()
        label.text = "New to SmartSociety?"
        label.font = .systemFont(ofSize: 13, weight: .medium)
        label.textColor = .textSecondary
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    // Social Login Divider
    private let dividerStackView: UIStackView = {
        let leftLine = UIView()
        leftLine.backgroundColor = .borderLight
        
        let label = UILabel()
        label.text = "or continue with"
        label.font = .systemFont(ofSize: 12, weight: .medium)
        label.textColor = .textSecondary
        label.textAlignment = .center
        
        let rightLine = UIView()
        rightLine.backgroundColor = .borderLight
        
        let stack = UIStackView(arrangedSubviews: [leftLine, label, rightLine])
        stack.axis = .horizontal
        stack.alignment = .center
        stack.distribution = .fill
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false
        
        leftLine.heightAnchor.constraint(equalToConstant: 1).isActive = true
        rightLine.heightAnchor.constraint(equalToConstant: 1).isActive = true
        leftLine.widthAnchor.constraint(equalTo: rightLine.widthAnchor).isActive = true
        
        return stack
    }()
    
    private lazy var appleSignInButton: ASAuthorizationAppleIDButton = {
        let btn = ASAuthorizationAppleIDButton(type: .signIn, style: .black)
        btn.cornerRadius = 14
        btn.addTarget(self, action: #selector(didTapAppleSignIn), for: .touchUpInside)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
    
    private lazy var googleSignInButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.backgroundColor = .cardBackground
        btn.makeCard(cornerRadius: 14)
        btn.addBorder(color: .borderLight, width: 1.0)
        
        let icon = UIImageView(image: UIImage(systemName: "g.circle.fill"))
        icon.tintColor = UIColor(red: 0.86, green: 0.26, blue: 0.22, alpha: 1.0)
        icon.contentMode = .scaleAspectFit
        icon.translatesAutoresizingMaskIntoConstraints = false
        
        let label = UILabel()
        label.text = "Sign in with Google"
        label.font = .systemFont(ofSize: 15, weight: .semibold)
        label.textColor = .textPrimary
        label.translatesAutoresizingMaskIntoConstraints = false
        
        btn.addSubview(icon)
        btn.addSubview(label)
        
        NSLayoutConstraint.activate([
            icon.leadingAnchor.constraint(equalTo: btn.leadingAnchor, constant: 18),
            icon.centerYAnchor.constraint(equalTo: btn.centerYAnchor),
            icon.widthAnchor.constraint(equalToConstant: 24),
            icon.heightAnchor.constraint(equalToConstant: 24),
            
            label.centerXAnchor.constraint(equalTo: btn.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: btn.centerYAnchor)
        ])
        
        btn.addTarget(self, action: #selector(didTapGoogleSignIn), for: .touchUpInside)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
    
    private let termsNoticeLabel: UILabel = {
        let label = UILabel()
        label.text = "By signing in, you agree to our Terms of Service and Privacy Policy"
        label.font = .systemFont(ofSize: 11, weight: .regular)
        label.textColor = .textSecondary
        label.textAlignment = .center
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let demoCredentialsLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 11, weight: .semibold)
        label.textColor = .primaryBrand
        label.textAlignment = .center
        label.numberOfLines = 0
        label.isHidden = true
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    // MARK: - Lifecycle
    override func setupUI() {
        view.backgroundColor = .systemBackground
        navigationController?.setNavigationBarHidden(true, animated: false)
        
        // Numeric keypad has no return key, so a "Done" accessory dismisses the keyboard.
        addKeyboardDoneButton(to: [mobileTextField, passwordTextField])
        passwordTextField.delegate = self
        
        if EnvironmentConfig.shared.isDemoMode {
            demoCredentialsLabel.isHidden = false
            demoCredentialsLabel.text = "Demo account → 9876543210 / demo@123"
        }
        
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        contentView.addSubview(heroContainerView)
        heroContainerView.addSubview(logoImageView)
        heroContainerView.addSubview(appNameLabel)
        heroContainerView.addSubview(taglineLabel)
        
        contentView.addSubview(formCardView)
        formCardView.addSubview(mobileContainerView)
        mobileContainerView.addSubview(countryCodeLabel)
        mobileContainerView.addSubview(mobileTextField)
        
        formCardView.addSubview(passwordContainerView)
        passwordContainerView.addSubview(lockIconImageView)
        passwordContainerView.addSubview(passwordTextField)
        passwordContainerView.addSubview(passwordVisibilityButton)
        
        formCardView.addSubview(forgotPasswordButton)
        formCardView.addSubview(signInButton)
        
        contentView.addSubview(demoCredentialsLabel)
        contentView.addSubview(newUserLabel)
        contentView.addSubview(registerNowButton)
        contentView.addSubview(dividerStackView)
        contentView.addSubview(appleSignInButton)
        contentView.addSubview(googleSignInButton)
        contentView.addSubview(termsNoticeLabel)
        
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            heroContainerView.topAnchor.constraint(equalTo: contentView.safeAreaLayoutGuide.topAnchor, constant: 28),
            heroContainerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            heroContainerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            
            logoImageView.topAnchor.constraint(equalTo: heroContainerView.topAnchor),
            logoImageView.centerXAnchor.constraint(equalTo: heroContainerView.centerXAnchor),
            logoImageView.widthAnchor.constraint(equalToConstant: 72),
            logoImageView.heightAnchor.constraint(equalToConstant: 72),
            
            appNameLabel.topAnchor.constraint(equalTo: logoImageView.bottomAnchor, constant: 12),
            appNameLabel.leadingAnchor.constraint(equalTo: heroContainerView.leadingAnchor),
            appNameLabel.trailingAnchor.constraint(equalTo: heroContainerView.trailingAnchor),
            
            taglineLabel.topAnchor.constraint(equalTo: appNameLabel.bottomAnchor, constant: 4),
            taglineLabel.leadingAnchor.constraint(equalTo: heroContainerView.leadingAnchor),
            taglineLabel.trailingAnchor.constraint(equalTo: heroContainerView.trailingAnchor),
            taglineLabel.bottomAnchor.constraint(equalTo: heroContainerView.bottomAnchor),
            
            formCardView.topAnchor.constraint(equalTo: heroContainerView.bottomAnchor, constant: 28),
            formCardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            formCardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            
            mobileContainerView.topAnchor.constraint(equalTo: formCardView.topAnchor, constant: 20),
            mobileContainerView.leadingAnchor.constraint(equalTo: formCardView.leadingAnchor, constant: 16),
            mobileContainerView.trailingAnchor.constraint(equalTo: formCardView.trailingAnchor, constant: -16),
            mobileContainerView.heightAnchor.constraint(equalToConstant: 52),
            
            countryCodeLabel.leadingAnchor.constraint(equalTo: mobileContainerView.leadingAnchor, constant: 14),
            countryCodeLabel.centerYAnchor.constraint(equalTo: mobileContainerView.centerYAnchor),
            
            mobileTextField.leadingAnchor.constraint(equalTo: countryCodeLabel.trailingAnchor, constant: 12),
            mobileTextField.trailingAnchor.constraint(equalTo: mobileContainerView.trailingAnchor, constant: -12),
            mobileTextField.centerYAnchor.constraint(equalTo: mobileContainerView.centerYAnchor),
            
            passwordContainerView.topAnchor.constraint(equalTo: mobileContainerView.bottomAnchor, constant: 14),
            passwordContainerView.leadingAnchor.constraint(equalTo: formCardView.leadingAnchor, constant: 16),
            passwordContainerView.trailingAnchor.constraint(equalTo: formCardView.trailingAnchor, constant: -16),
            passwordContainerView.heightAnchor.constraint(equalToConstant: 52),
            
            lockIconImageView.leadingAnchor.constraint(equalTo: passwordContainerView.leadingAnchor, constant: 14),
            lockIconImageView.centerYAnchor.constraint(equalTo: passwordContainerView.centerYAnchor),
            lockIconImageView.widthAnchor.constraint(equalToConstant: 20),
            lockIconImageView.heightAnchor.constraint(equalToConstant: 20),
            
            passwordTextField.leadingAnchor.constraint(equalTo: lockIconImageView.trailingAnchor, constant: 12),
            passwordTextField.trailingAnchor.constraint(equalTo: passwordVisibilityButton.leadingAnchor, constant: -8),
            passwordTextField.centerYAnchor.constraint(equalTo: passwordContainerView.centerYAnchor),
            
            passwordVisibilityButton.trailingAnchor.constraint(equalTo: passwordContainerView.trailingAnchor, constant: -14),
            passwordVisibilityButton.centerYAnchor.constraint(equalTo: passwordContainerView.centerYAnchor),
            passwordVisibilityButton.widthAnchor.constraint(equalToConstant: 28),
            passwordVisibilityButton.heightAnchor.constraint(equalToConstant: 28),
            
            forgotPasswordButton.topAnchor.constraint(equalTo: passwordContainerView.bottomAnchor, constant: 8),
            forgotPasswordButton.trailingAnchor.constraint(equalTo: formCardView.trailingAnchor, constant: -16),
            forgotPasswordButton.heightAnchor.constraint(equalToConstant: 24),
            
            signInButton.topAnchor.constraint(equalTo: forgotPasswordButton.bottomAnchor, constant: 12),
            signInButton.leadingAnchor.constraint(equalTo: formCardView.leadingAnchor, constant: 16),
            signInButton.trailingAnchor.constraint(equalTo: formCardView.trailingAnchor, constant: -16),
            signInButton.heightAnchor.constraint(equalToConstant: 50),
            signInButton.bottomAnchor.constraint(equalTo: formCardView.bottomAnchor, constant: -20),
            
            demoCredentialsLabel.topAnchor.constraint(equalTo: formCardView.bottomAnchor, constant: 12),
            demoCredentialsLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            demoCredentialsLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),
            
            newUserLabel.topAnchor.constraint(equalTo: demoCredentialsLabel.bottomAnchor, constant: 16),
            newUserLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            newUserLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),
            
            registerNowButton.topAnchor.constraint(equalTo: newUserLabel.bottomAnchor, constant: 8),
            registerNowButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            registerNowButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            registerNowButton.heightAnchor.constraint(equalToConstant: 50),
            
            dividerStackView.topAnchor.constraint(equalTo: registerNowButton.bottomAnchor, constant: 24),
            dividerStackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 32),
            dividerStackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -32),
            
            appleSignInButton.topAnchor.constraint(equalTo: dividerStackView.bottomAnchor, constant: 20),
            appleSignInButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            appleSignInButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            appleSignInButton.heightAnchor.constraint(equalToConstant: 50),
            
            googleSignInButton.topAnchor.constraint(equalTo: appleSignInButton.bottomAnchor, constant: 12),
            googleSignInButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            googleSignInButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            googleSignInButton.heightAnchor.constraint(equalToConstant: 50),
            
            termsNoticeLabel.topAnchor.constraint(equalTo: googleSignInButton.bottomAnchor, constant: 20),
            termsNoticeLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 32),
            termsNoticeLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -32),
            termsNoticeLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -30)
        ])
    }
    
    override func bindViewModel() {
        viewModel.onStateChange = { [weak self] state in
            self?.handleStateChange(state)
        }
        
        viewModel.onSignInSuccess = {
            AppCoordinator.shared.showMainDashboard()
        }
        
        viewModel.onMultiSocietySelectionRequired = { _ in
            AppCoordinator.shared.showMainDashboard()
        }
    }
    
    /// Called by the registration screen once an account has been created.
    func prefillAfterRegistration(mobile: String) {
        mobileTextField.text = mobile
        passwordTextField.text = ""
    }
    
    // MARK: - Actions
    @objc private func didTapSignIn() {
        view.endEditing(true)
        viewModel.signIn(mobile: mobileTextField.text ?? "", password: passwordTextField.text ?? "")
    }
    
    @objc private func didTapRegisterNow() {
        view.endEditing(true)
        let registrationVC = RegistrationViewController(prefilledMobile: mobileTextField.text ?? "")
        navigationController?.pushViewController(registrationVC, animated: true)
    }
    
    @objc private func didTapForgotPassword() {
        view.endEditing(true)
        let forgotVC = ForgotPasswordViewController(prefilledMobile: mobileTextField.text ?? "")
        navigationController?.pushViewController(forgotVC, animated: true)
    }
    
    @objc private func didTapTogglePasswordVisibility() {
        passwordTextField.isSecureTextEntry.toggle()
        let iconName = passwordTextField.isSecureTextEntry ? "eye.slash.fill" : "eye.fill"
        passwordVisibilityButton.setImage(UIImage(systemName: iconName), for: .normal)
        passwordVisibilityButton.accessibilityLabel = passwordTextField.isSecureTextEntry ? "Show password" : "Hide password"
    }
    
    @objc private func didTapAppleSignIn() {
        let appleIDProvider = ASAuthorizationAppleIDProvider()
        let request = appleIDProvider.createRequest()
        request.requestedScopes = [.fullName, .email]
        
        let authorizationController = ASAuthorizationController(authorizationRequests: [request])
        authorizationController.delegate = self
        authorizationController.presentationContextProvider = self
        authorizationController.performRequests()
    }
    
    @objc private func didTapGoogleSignIn() {
        let sampleGoogleToken = "sample_google_oauth_token_\(UUID().uuidString)"
        viewModel.handleGoogleSignIn(idToken: sampleGoogleToken, email: "user@gmail.com", name: "Google Resident")
    }
}

// MARK: - UITextFieldDelegate
extension LoginViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        if textField == passwordTextField {
            didTapSignIn()
        }
        return true
    }
}

// MARK: - ASAuthorizationControllerDelegate & Presentation
extension LoginViewController: ASAuthorizationControllerDelegate, ASAuthorizationControllerPresentationContextProviding {
    func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
        return view.window ?? UIWindow()
    }
    
    func authorizationController(controller: ASAuthorizationController, didCompleteWithAuthorization authorization: ASAuthorization) {
        viewModel.handleAppleSignIn(authorization: authorization)
    }
    
    func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: Error) {
        showToast(message: "Apple Sign-In canceled or failed")
    }
}
