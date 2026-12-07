import UIKit

protocol OTPInputViewDelegate: AnyObject {
    func didFinishEnteringOTP(_ otp: String)
    func otpDidChange(_ otp: String)
}

final class OTPInputView: UIView, UITextFieldDelegate {
    
    weak var delegate: OTPInputViewDelegate?
    
    private let digitCount = 6
    private var textFields: [UITextField] = []
    private let stackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.alignment = .fill
        stack.distribution = .fillEqually
        stack.spacing = 10
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupView()
    }
    
    private func setupView() {
        addSubview(stackView)
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: topAnchor),
            stackView.leadingAnchor.constraint(equalTo: leadingAnchor),
            stackView.trailingAnchor.constraint(equalTo: trailingAnchor),
            stackView.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
        
        for i in 0..<digitCount {
            let tf = BackspaceDetectingTextField()
            tf.tag = i
            tf.delegate = self
            tf.backspaceDelegate = self
            tf.keyboardType = .numberPad
            tf.textAlignment = .center
            tf.font = .systemFont(ofSize: 22, weight: .bold)
            tf.textColor = .textPrimary
            tf.backgroundColor = .secondarySystemBackground
            tf.layer.cornerRadius = 12
            tf.layer.borderWidth = 1.5
            tf.layer.borderColor = UIColor.borderLight.cgColor
            tf.translatesAutoresizingMaskIntoConstraints = false
            
            tf.addTarget(self, action: #selector(textFieldDidChange(_:)), for: .editingChanged)
            
            textFields.append(tf)
            stackView.addArrangedSubview(tf)
        }
    }
    
    var currentOTP: String {
        return textFields.compactMap { $0.text }.joined()
    }
    
    func clear() {
        textFields.forEach {
            $0.text = ""
            $0.layer.borderColor = UIColor.borderLight.cgColor
        }
        textFields.first?.becomeFirstResponder()
    }
    
    /// Adds a "Done" accessory to every digit field so the numeric keypad can be dismissed.
    func addKeyboardDoneButton() {
        textFields.forEach { $0.addKeyboardDoneButton() }
    }
    
    func focusFirst() {
        textFields.first?.becomeFirstResponder()
    }
    
    @objc private func textFieldDidChange(_ textField: UITextField) {
        guard let text = textField.text else { return }
        
        // Handle multi-character paste (e.g. user pasted 6 digits)
        if text.count > 1 {
            let digits = Array(text.prefix(digitCount))
            for (index, char) in digits.enumerated() {
                if index < textFields.count {
                    textFields[index].text = String(char)
                    highlightField(textFields[index], active: true)
                }
            }
            if digits.count == digitCount {
                textFields.last?.resignFirstResponder()
                delegate?.didFinishEnteringOTP(currentOTP)
            } else if digits.count < textFields.count {
                textFields[digits.count].becomeFirstResponder()
            }
            delegate?.otpDidChange(currentOTP)
            return
        }
        
        let currentIndex = textField.tag
        if !text.isEmpty {
            highlightField(textField, active: true)
            if currentIndex < digitCount - 1 {
                textFields[currentIndex + 1].becomeFirstResponder()
            } else {
                textField.resignFirstResponder()
                delegate?.didFinishEnteringOTP(currentOTP)
            }
        } else {
            highlightField(textField, active: false)
        }
        
        delegate?.otpDidChange(currentOTP)
    }
    
    private func highlightField(_ textField: UITextField, active: Bool) {
        UIView.animate(withDuration: 0.2) {
            textField.layer.borderColor = active ? UIColor.primaryBrand.cgColor : UIColor.borderLight.cgColor
            textField.backgroundColor = active ? UIColor.systemBackground : UIColor.secondarySystemBackground
        }
    }
    
    func textFieldDidBeginEditing(_ textField: UITextField) {
        highlightField(textField, active: true)
    }
    
    func textFieldDidEndEditing(_ textField: UITextField) {
        if textField.text?.isEmpty ?? true {
            highlightField(textField, active: false)
        }
    }
}

// MARK: - Backspace detecting textfield
protocol BackspaceDetectingDelegate: AnyObject {
    func textFieldDidDetectBackspace(_ textField: UITextField)
}

final class BackspaceDetectingTextField: UITextField {
    weak var backspaceDelegate: BackspaceDetectingDelegate?
    
    override func deleteBackward() {
        let wasEmpty = text?.isEmpty ?? true
        super.deleteBackward()
        if wasEmpty {
            backspaceDelegate?.textFieldDidDetectBackspace(self)
        }
    }
}

extension OTPInputView: BackspaceDetectingDelegate {
    func textFieldDidDetectBackspace(_ textField: UITextField) {
        let currentIndex = textField.tag
        if currentIndex > 0 {
            let prevField = textFields[currentIndex - 1]
            prevField.text = ""
            highlightField(prevField, active: false)
            prevField.becomeFirstResponder()
        }
    }
}
