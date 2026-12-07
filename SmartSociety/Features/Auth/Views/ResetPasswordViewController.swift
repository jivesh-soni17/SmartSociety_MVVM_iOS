import UIKit

final class ResetPasswordViewController: BaseViewController {
    
    private let viewModel: ResetPasswordViewModel
    
    // MARK: - UI Components
    private let iconImageView: UIImageView = {
        let iv = UIImageView()
        let config = UIImage.SymbolConfiguration(pointSize: 44, weight: .semibold)
        iv.image = UIImage(systemName: "lock.rotation", withConfiguration: config)
        iv.tintColor = .primaryBrand
        iv.contentMode = .scaleAspectFit
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "Set New Password"
        label.font = .systemFont(ofSize: 26, weight: .bold)
        label.textColor = .textPrimary
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let subtitleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 14, weight: .regular)
        label.textColor = .textSecondary
        label.textAlignment = .center
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let cardView: UIView = {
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
    
    private lazy var newPasswordField = Self.makeSecureField(placeholder: "New password (min 6 characters)",
                                                             icon: "lock.fill")
    private lazy var confirmPasswordField = Self.makeSecureField(placeholder: "Confirm new password",
                                                                 icon: "lock.rotation")
    
    private lazy var updateButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle("Update Password", for: .normal)
        btn.setTitleColor(.white, for: .normal)
        btn.titleLabel?.font = .systemFont(ofSize: 16, weight: .bold)
        btn.backgroundColor = .primaryBrand
        btn.layer.cornerRadius = 14
        btn.addTarget(self, action: #selector(didTapUpdate), for: .touchUpInside)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
    
    // MARK: - Init
    init(mobile: String, verifiedOTP: String) {
        self.viewModel = ResetPasswordViewModel(mobile: mobile, verifiedOTP: verifiedOTP)
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Lifecycle
    override func setupUI() {
        view.backgroundColor = .systemBackground
        navigationController?.setNavigationBarHidden(true, animated: false)
        
        subtitleLabel.text = "Choose a new password for +91 \(viewModel.mobile)."
        
        let fields = [newPasswordField, confirmPasswordField]
        addKeyboardDoneButton(to: fields)
        fields.forEach { $0.delegate = self }
        
        view.addSubview(iconImageView)
        view.addSubview(titleLabel)
        view.addSubview(subtitleLabel)
        view.addSubview(cardView)
        cardView.addSubview(formStackView)
        
        fields.forEach { formStackView.addArrangedSubview(Self.wrap($0)) }
        formStackView.addArrangedSubview(updateButton)
        updateButton.heightAnchor.constraint(equalToConstant: 50).isActive = true
        
        NSLayoutConstraint.activate([
            iconImageView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 40),
            iconImageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            iconImageView.widthAnchor.constraint(equalToConstant: 64),
            iconImageView.heightAnchor.constraint(equalToConstant: 64),
            
            titleLabel.topAnchor.constraint(equalTo: iconImageView.bottomAnchor, constant: 16),
            titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            titleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            
            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            subtitleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 32),
            subtitleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -32),
            
            cardView.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: 28),
            cardView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            cardView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            formStackView.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 20),
            formStackView.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 16),
            formStackView.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -16),
            formStackView.bottomAnchor.constraint(equalTo: cardView.bottomAnchor, constant: -20)
        ])
    }
    
    override func bindViewModel() {
        viewModel.onStateChange = { [weak self] state in
            self?.handleStateChange(state)
        }
        
        viewModel.onPasswordResetSuccess = { [weak self] mobile in
            guard let self = self else { return }
            
            if let loginVC = self.navigationController?.viewControllers
                .compactMap({ $0 as? LoginViewController })
                .first {
                loginVC.prefillAfterRegistration(mobile: mobile)
                self.navigationController?.popToViewController(loginVC, animated: true)
                loginVC.showToast(message: "Password updated. Please sign in with your new password.")
            } else {
                self.showAlert(message: "Password updated. Please sign in with your new password.") { [weak self] in
                    self?.navigationController?.popToRootViewController(animated: true)
                }
            }
        }
    }
    
    // MARK: - Actions
    @objc private func didTapUpdate() {
        view.endEditing(true)
        viewModel.resetPassword(newPassword: newPasswordField.text ?? "",
                                confirmPassword: confirmPasswordField.text ?? "")
    }
    
    // MARK: - Field Factory
    private static func makeSecureField(placeholder: String, icon: String) -> UITextField {
        let tf = UITextField()
        tf.placeholder = placeholder
        tf.isSecureTextEntry = true
        tf.textContentType = .newPassword
        tf.autocapitalizationType = .none
        tf.autocorrectionType = .no
        tf.font = .systemFont(ofSize: 15, weight: .medium)
        tf.textColor = .textPrimary
        tf.returnKeyType = .done
        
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
extension ResetPasswordViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
}
