import UIKit

final class RegistrationViewController: BaseViewController {
    
    private let viewModel: RegistrationViewModel
    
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
    
    private let backButton: UIButton = {
        let btn = UIButton(type: .system)
        let config = UIImage.SymbolConfiguration(pointSize: 18, weight: .semibold)
        btn.setImage(UIImage(systemName: "chevron.left", withConfiguration: config), for: .normal)
        btn.tintColor = .textPrimary
        btn.backgroundColor = .secondarySystemBackground
        btn.layer.cornerRadius = 20
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "Create Your Account"
        label.font = .systemFont(ofSize: 26, weight: .bold)
        label.textColor = .textPrimary
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let subtitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Register with your mobile number and set a password to sign in."
        label.font = .systemFont(ofSize: 14, weight: .regular)
        label.textColor = .textSecondary
        label.numberOfLines = 0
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
    
    private let formStackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 14
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()
    
    private lazy var fullNameField = Self.makeTextField(placeholder: "Full name", icon: "person.fill")
    private lazy var mobileField = Self.makeTextField(placeholder: "10-digit mobile number",
                                                      icon: "phone.fill",
                                                      keyboard: .phonePad)
    private lazy var emailField = Self.makeTextField(placeholder: "Email address (optional)",
                                                     icon: "envelope.fill",
                                                     keyboard: .emailAddress)
    private lazy var passwordField = Self.makeTextField(placeholder: "Create password (min 6 characters)",
                                                        icon: "lock.fill",
                                                        isSecure: true)
    private lazy var confirmPasswordField = Self.makeTextField(placeholder: "Confirm password",
                                                               icon: "lock.rotation",
                                                               isSecure: true)
    
    private lazy var registerButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle("Register", for: .normal)
        btn.setTitleColor(.white, for: .normal)
        btn.titleLabel?.font = .systemFont(ofSize: 16, weight: .bold)
        btn.backgroundColor = .primaryBrand
        btn.layer.cornerRadius = 14
        btn.addTarget(self, action: #selector(didTapRegister), for: .touchUpInside)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
    
    private lazy var alreadyRegisteredButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle("Already registered? Sign In", for: .normal)
        btn.setTitleColor(.primaryBrand, for: .normal)
        btn.titleLabel?.font = .systemFont(ofSize: 14, weight: .semibold)
        btn.addTarget(self, action: #selector(didTapBack), for: .touchUpInside)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
    
    private var allTextFields: [UITextField] {
        return [fullNameField, mobileField, emailField, passwordField, confirmPasswordField]
    }
    
    // MARK: - Init
    init(prefilledMobile: String) {
        self.viewModel = RegistrationViewModel(prefilledMobile: prefilledMobile)
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Lifecycle
    override func setupUI() {
        view.backgroundColor = .systemBackground
        navigationController?.setNavigationBarHidden(true, animated: false)
        
        mobileField.text = viewModel.prefilledMobile
        
        // "Done" dismisses the keyboard, required for the numeric pad which has no return key.
        addKeyboardDoneButton(to: allTextFields)
        allTextFields.forEach { $0.delegate = self }
        
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        contentView.addSubview(backButton)
        contentView.addSubview(titleLabel)
        contentView.addSubview(subtitleLabel)
        contentView.addSubview(formCardView)
        formCardView.addSubview(formStackView)
        contentView.addSubview(alreadyRegisteredButton)
        
        allTextFields.forEach { formStackView.addArrangedSubview(Self.wrap($0)) }
        formStackView.addArrangedSubview(registerButton)
        registerButton.heightAnchor.constraint(equalToConstant: 50).isActive = true
        
        backButton.addTarget(self, action: #selector(didTapBack), for: .touchUpInside)
        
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
            
            backButton.topAnchor.constraint(equalTo: contentView.safeAreaLayoutGuide.topAnchor, constant: 12),
            backButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            backButton.widthAnchor.constraint(equalToConstant: 40),
            backButton.heightAnchor.constraint(equalToConstant: 40),
            
            titleLabel.topAnchor.constraint(equalTo: backButton.bottomAnchor, constant: 20),
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),
            
            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            subtitleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            subtitleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),
            
            formCardView.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: 24),
            formCardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            formCardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            
            formStackView.topAnchor.constraint(equalTo: formCardView.topAnchor, constant: 20),
            formStackView.leadingAnchor.constraint(equalTo: formCardView.leadingAnchor, constant: 16),
            formStackView.trailingAnchor.constraint(equalTo: formCardView.trailingAnchor, constant: -16),
            formStackView.bottomAnchor.constraint(equalTo: formCardView.bottomAnchor, constant: -20),
            
            alreadyRegisteredButton.topAnchor.constraint(equalTo: formCardView.bottomAnchor, constant: 18),
            alreadyRegisteredButton.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            alreadyRegisteredButton.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -30)
        ])
    }
    
    override func bindViewModel() {
        viewModel.onStateChange = { [weak self] state in
            self?.handleStateChange(state)
        }
        
        viewModel.onRegistrationSuccess = { [weak self] mobile in
            guard let self = self else { return }
            self.returnToSignIn(with: mobile)
        }
    }
    
    // MARK: - Navigation
    private func returnToSignIn(with mobile: String) {
        if let loginVC = navigationController?.viewControllers
            .compactMap({ $0 as? LoginViewController })
            .first {
            loginVC.prefillAfterRegistration(mobile: mobile)
            navigationController?.popToViewController(loginVC, animated: true)
            loginVC.showToast(message: "Registration successful. Please sign in with your password.")
        } else {
            showAlert(message: "Registration successful. Please sign in with your password.") { [weak self] in
                self?.navigationController?.popViewController(animated: true)
            }
        }
    }
    
    // MARK: - Actions
    @objc private func didTapBack() {
        navigationController?.popViewController(animated: true)
    }
    
    @objc private func didTapRegister() {
        view.endEditing(true)
        viewModel.register(
            fullName: fullNameField.text ?? "",
            mobile: mobileField.text ?? "",
            email: emailField.text ?? "",
            password: passwordField.text ?? "",
            confirmPassword: confirmPasswordField.text ?? ""
        )
    }
    
    // MARK: - Field Factory
    private static func makeTextField(placeholder: String,
                                      icon: String,
                                      keyboard: UIKeyboardType = .default,
                                      isSecure: Bool = false) -> UITextField {
        let tf = UITextField()
        tf.placeholder = placeholder
        tf.keyboardType = keyboard
        tf.isSecureTextEntry = isSecure
        tf.font = .systemFont(ofSize: 15, weight: .medium)
        tf.textColor = .textPrimary
        tf.autocorrectionType = .no
        tf.returnKeyType = .done
        
        if isSecure {
            tf.textContentType = .newPassword
            tf.autocapitalizationType = .none
        } else if keyboard == .emailAddress {
            tf.autocapitalizationType = .none
            tf.clearButtonMode = .whileEditing
        } else {
            tf.autocapitalizationType = .words
            tf.clearButtonMode = .whileEditing
        }
        
        let iconView = UIImageView(image: UIImage(systemName: icon))
        iconView.tintColor = .textSecondary
        iconView.contentMode = .scaleAspectFit
        iconView.frame = CGRect(x: 0, y: 0, width: 22, height: 20)
        
        let container = UIView(frame: CGRect(x: 0, y: 0, width: 34, height: 20))
        container.addSubview(iconView)
        tf.leftView = container
        tf.leftViewMode = .always
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }
    
    private static func wrap(_ field: UITextField) -> UIView {
        let container = UIView()
        container.backgroundColor = .secondarySystemBackground
        container.layer.cornerRadius = 12
        container.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(field)
        
        NSLayoutConstraint.activate([
            container.heightAnchor.constraint(equalToConstant: 52),
            field.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 12),
            field.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -12),
            field.centerYAnchor.constraint(equalTo: container.centerYAnchor)
        ])
        return container
    }
}

// MARK: - UITextFieldDelegate
extension RegistrationViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
}
