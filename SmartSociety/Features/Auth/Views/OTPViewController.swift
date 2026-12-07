import UIKit

final class OTPViewController: BaseViewController {
    
    private let viewModel: OTPViewModel
    private var resendTimer: Timer?
    private var countdownSeconds = 30
    /// Populated only in demo mode, where there is no SMS gateway to deliver the code.
    private var demoOTP: String?
    
    // MARK: - UI Elements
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
    
    private let shieldImageView: UIImageView = {
        let iv = UIImageView()
        let config = UIImage.SymbolConfiguration(pointSize: 44, weight: .semibold)
        iv.image = UIImage(systemName: "lock.shield.fill", withConfiguration: config)
        iv.tintColor = .primaryBrand
        iv.contentMode = .scaleAspectFit
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "Verify Your Number"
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
    
    private let demoHintLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 13, weight: .semibold)
        label.textColor = .primaryBrand
        label.textAlignment = .center
        label.numberOfLines = 0
        label.isHidden = true
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let otpCardView: UIView = {
        let view = UIView()
        view.backgroundColor = .cardBackground
        view.makeCard(cornerRadius: 18)
        view.addBorder(color: .borderLight, width: 1.0)
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let otpInputView: OTPInputView = {
        let view = OTPInputView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private lazy var verifyButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle("Verify & Continue", for: .normal)
        btn.setTitleColor(.white, for: .normal)
        btn.titleLabel?.font = .systemFont(ofSize: 16, weight: .bold)
        btn.backgroundColor = .primaryBrand
        btn.layer.cornerRadius = 14
        btn.addTarget(self, action: #selector(didTapVerify), for: .touchUpInside)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
    
    private let timerLabel: UILabel = {
        let label = UILabel()
        label.text = "Resend code in 00:30"
        label.font = .systemFont(ofSize: 13, weight: .medium)
        label.textColor = .textSecondary
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var resendButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle("Resend OTP", for: .normal)
        btn.setTitleColor(.primaryBrand, for: .normal)
        btn.setTitleColor(.textSecondary, for: .disabled)
        btn.titleLabel?.font = .systemFont(ofSize: 14, weight: .bold)
        btn.isEnabled = false
        btn.addTarget(self, action: #selector(didTapResend), for: .touchUpInside)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
    
    // MARK: - Initializer
    init(mobile: String, demoOTP: String? = nil) {
        self.viewModel = OTPViewModel(mobile: mobile)
        self.demoOTP = demoOTP
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    deinit {
        resendTimer?.invalidate()
    }
    
    // MARK: - Lifecycle
    override func setupUI() {
        view.backgroundColor = .systemBackground
        navigationController?.setNavigationBarHidden(true, animated: false)
        
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        contentView.addSubview(backButton)
        contentView.addSubview(shieldImageView)
        contentView.addSubview(titleLabel)
        contentView.addSubview(subtitleLabel)
        contentView.addSubview(demoHintLabel)
        
        contentView.addSubview(otpCardView)
        otpCardView.addSubview(otpInputView)
        otpCardView.addSubview(verifyButton)
        
        contentView.addSubview(timerLabel)
        contentView.addSubview(resendButton)
        
        subtitleLabel.text = "We have sent a 6-digit code to your registered mobile: +91 \(viewModel.mobile)"
        updateDemoHint(with: demoOTP)
        
        backButton.addTarget(self, action: #selector(didTapBack), for: .touchUpInside)
        otpInputView.delegate = self
        // Numeric keypad has no return key, so a "Done" accessory dismisses the keyboard.
        otpInputView.addKeyboardDoneButton()
        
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
            
            shieldImageView.topAnchor.constraint(equalTo: backButton.bottomAnchor, constant: 24),
            shieldImageView.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            shieldImageView.widthAnchor.constraint(equalToConstant: 64),
            shieldImageView.heightAnchor.constraint(equalToConstant: 64),
            
            titleLabel.topAnchor.constraint(equalTo: shieldImageView.bottomAnchor, constant: 16),
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),
            
            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            subtitleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 32),
            subtitleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -32),
            
            demoHintLabel.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: 8),
            demoHintLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 32),
            demoHintLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -32),
            
            otpCardView.topAnchor.constraint(equalTo: demoHintLabel.bottomAnchor, constant: 24),
            otpCardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            otpCardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            
            otpInputView.topAnchor.constraint(equalTo: otpCardView.topAnchor, constant: 24),
            otpInputView.leadingAnchor.constraint(equalTo: otpCardView.leadingAnchor, constant: 16),
            otpInputView.trailingAnchor.constraint(equalTo: otpCardView.trailingAnchor, constant: -16),
            otpInputView.heightAnchor.constraint(equalToConstant: 54),
            
            verifyButton.topAnchor.constraint(equalTo: otpInputView.bottomAnchor, constant: 24),
            verifyButton.leadingAnchor.constraint(equalTo: otpCardView.leadingAnchor, constant: 16),
            verifyButton.trailingAnchor.constraint(equalTo: otpCardView.trailingAnchor, constant: -16),
            verifyButton.heightAnchor.constraint(equalToConstant: 50),
            verifyButton.bottomAnchor.constraint(equalTo: otpCardView.bottomAnchor, constant: -24),
            
            timerLabel.topAnchor.constraint(equalTo: otpCardView.bottomAnchor, constant: 24),
            timerLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            
            resendButton.topAnchor.constraint(equalTo: timerLabel.bottomAnchor, constant: 8),
            resendButton.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            resendButton.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -30)
        ])
        
        startResendTimer()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
            self?.otpInputView.focusFirst()
        }
    }
    
    override func bindViewModel() {
        viewModel.onStateChange = { [weak self] state in
            self?.handleStateChange(state)
        }
        
        viewModel.onOTPVerified = { [weak self] mobile, verifiedOTP in
            guard let self = self else { return }
            let resetVC = ResetPasswordViewController(mobile: mobile, verifiedOTP: verifiedOTP)
            self.navigationController?.pushViewController(resetVC, animated: true)
        }
    }
    
    // MARK: - Helpers
    private func updateDemoHint(with otp: String?) {
        demoOTP = otp
        guard let otp = otp else {
            demoHintLabel.isHidden = true
            return
        }
        demoHintLabel.isHidden = false
        demoHintLabel.text = "Demo mode: your code is \(otp)"
    }
    
    private func startResendTimer() {
        countdownSeconds = 30
        resendButton.isEnabled = false
        timerLabel.isHidden = false
        timerLabel.text = String(format: "Resend code in 00:%02d", countdownSeconds)
        
        resendTimer?.invalidate()
        resendTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] timer in
            guard let self = self else { return }
            self.countdownSeconds -= 1
            if self.countdownSeconds > 0 {
                self.timerLabel.text = String(format: "Resend code in 00:%02d", self.countdownSeconds)
            } else {
                timer.invalidate()
                self.timerLabel.isHidden = true
                self.resendButton.isEnabled = true
            }
        }
    }
    
    // MARK: - Actions
    @objc private func didTapBack() {
        navigationController?.popViewController(animated: true)
    }
    
    @objc private func didTapVerify() {
        view.endEditing(true)
        viewModel.verifyOTP(otp: otpInputView.currentOTP)
    }
    
    @objc private func didTapResend() {
        viewModel.resendOTP { [weak self] success, demoOTP in
            guard let self = self, success else { return }
            self.showToast(message: "A fresh verification code has been sent.")
            self.otpInputView.clear()
            self.updateDemoHint(with: demoOTP)
            self.startResendTimer()
        }
    }
}

// MARK: - OTPInputViewDelegate
extension OTPViewController: OTPInputViewDelegate {
    func didFinishEnteringOTP(_ otp: String) {
        viewModel.verifyOTP(otp: otp)
    }
    
    func otpDidChange(_ otp: String) {
        // Real-time feedback if needed
    }
}
