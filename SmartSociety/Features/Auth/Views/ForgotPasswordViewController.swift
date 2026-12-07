import UIKit

final class ForgotPasswordViewController: BaseViewController {
    
    private let viewModel: ForgotPasswordViewModel
    
    // MARK: - UI Components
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
    
    private let iconImageView: UIImageView = {
        let iv = UIImageView()
        let config = UIImage.SymbolConfiguration(pointSize: 44, weight: .semibold)
        iv.image = UIImage(systemName: "key.horizontal.fill", withConfiguration: config)
        iv.tintColor = .primaryBrand
        iv.contentMode = .scaleAspectFit
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "Forgot Password?"
        label.font = .systemFont(ofSize: 26, weight: .bold)
        label.textColor = .textPrimary
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let subtitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Enter your registered mobile number and we will send a 6-digit OTP to reset your password."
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
        tf.placeholder = "Registered mobile number"
        tf.keyboardType = .phonePad
        tf.textContentType = .telephoneNumber
        tf.font = .systemFont(ofSize: 15, weight: .medium)
        tf.textColor = .textPrimary
        tf.clearButtonMode = .whileEditing
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()
    
    private lazy var sendOTPButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle("Send OTP", for: .normal)
        btn.setTitleColor(.white, for: .normal)
        btn.titleLabel?.font = .systemFont(ofSize: 16, weight: .bold)
        btn.backgroundColor = .primaryBrand
        btn.layer.cornerRadius = 14
        btn.addTarget(self, action: #selector(didTapSendOTP), for: .touchUpInside)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
    
    // MARK: - Init
    init(prefilledMobile: String) {
        self.viewModel = ForgotPasswordViewModel(prefilledMobile: prefilledMobile)
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Lifecycle
    override func setupUI() {
        view.backgroundColor = .systemBackground
        navigationController?.setNavigationBarHidden(true, animated: false)
        
        mobileTextField.text = viewModel.prefilledMobile
        addKeyboardDoneButton(to: [mobileTextField])
        
        view.addSubview(backButton)
        view.addSubview(iconImageView)
        view.addSubview(titleLabel)
        view.addSubview(subtitleLabel)
        view.addSubview(cardView)
        cardView.addSubview(mobileContainerView)
        mobileContainerView.addSubview(countryCodeLabel)
        mobileContainerView.addSubview(mobileTextField)
        cardView.addSubview(sendOTPButton)
        
        backButton.addTarget(self, action: #selector(didTapBack), for: .touchUpInside)
        
        NSLayoutConstraint.activate([
            backButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 12),
            backButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            backButton.widthAnchor.constraint(equalToConstant: 40),
            backButton.heightAnchor.constraint(equalToConstant: 40),
            
            iconImageView.topAnchor.constraint(equalTo: backButton.bottomAnchor, constant: 28),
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
            
            mobileContainerView.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 20),
            mobileContainerView.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 16),
            mobileContainerView.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -16),
            mobileContainerView.heightAnchor.constraint(equalToConstant: 52),
            
            countryCodeLabel.leadingAnchor.constraint(equalTo: mobileContainerView.leadingAnchor, constant: 14),
            countryCodeLabel.centerYAnchor.constraint(equalTo: mobileContainerView.centerYAnchor),
            
            mobileTextField.leadingAnchor.constraint(equalTo: countryCodeLabel.trailingAnchor, constant: 12),
            mobileTextField.trailingAnchor.constraint(equalTo: mobileContainerView.trailingAnchor, constant: -12),
            mobileTextField.centerYAnchor.constraint(equalTo: mobileContainerView.centerYAnchor),
            
            sendOTPButton.topAnchor.constraint(equalTo: mobileContainerView.bottomAnchor, constant: 18),
            sendOTPButton.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 16),
            sendOTPButton.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -16),
            sendOTPButton.heightAnchor.constraint(equalToConstant: 50),
            sendOTPButton.bottomAnchor.constraint(equalTo: cardView.bottomAnchor, constant: -20)
        ])
    }
    
    override func bindViewModel() {
        viewModel.onStateChange = { [weak self] state in
            self?.handleStateChange(state)
        }
        
        viewModel.onResetOTPSent = { [weak self] mobile, demoOTP in
            guard let self = self else { return }
            let otpVC = OTPViewController(mobile: mobile, demoOTP: demoOTP)
            self.navigationController?.pushViewController(otpVC, animated: true)
        }
    }
    
    // MARK: - Actions
    @objc private func didTapBack() {
        navigationController?.popViewController(animated: true)
    }
    
    @objc private func didTapSendOTP() {
        view.endEditing(true)
        viewModel.sendResetOTP(mobile: mobileTextField.text ?? "")
    }
}
