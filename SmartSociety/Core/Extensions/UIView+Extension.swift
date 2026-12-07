import UIKit

extension UIView {
    func makeCard(cornerRadius: CGFloat = AppConstants.Design.cornerRadius,
                  shadowColor: UIColor = UIColor.black.withAlphaComponent(0.08),
                  shadowRadius: CGFloat = 8.0,
                  shadowOffset: CGSize = CGSize(width: 0, height: 4),
                  shadowOpacity: Float = 1.0) {
        self.layer.cornerRadius = cornerRadius
        self.layer.shadowColor = shadowColor.cgColor
        self.layer.shadowRadius = shadowRadius
        self.layer.shadowOffset = shadowOffset
        self.layer.shadowOpacity = shadowOpacity
        self.layer.masksToBounds = false
    }
    
    func addBorder(color: UIColor = .borderLight, width: CGFloat = 1.0) {
        self.layer.borderColor = color.cgColor
        self.layer.borderWidth = width
    }
    
    func applyGradient(colors: [UIColor], startPoint: CGPoint = CGPoint(x: 0, y: 0), endPoint: CGPoint = CGPoint(x: 1, y: 1)) {
        let gradientLayer = CAGradientLayer()
        gradientLayer.colors = colors.map { $0.cgColor }
        gradientLayer.startPoint = startPoint
        gradientLayer.endPoint = endPoint
        gradientLayer.frame = self.bounds
        gradientLayer.cornerRadius = self.layer.cornerRadius
        self.layer.insertSublayer(gradientLayer, at: 0)
    }
}

// MARK: - Keyboard Accessory
extension UITextField {
    /// Attaches a toolbar with a trailing "Done" button that dismisses the keyboard when tapped.
    /// Useful for `.numberPad` / `.phonePad` keyboards which have no return key.
    func addKeyboardDoneButton(title: String = "Done") {
        let toolbar = UIToolbar()
        toolbar.sizeToFit()
        toolbar.barTintColor = .secondarySystemBackground
        toolbar.tintColor = .primaryBrand

        let flexibleSpace = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        let doneButton = UIBarButtonItem(
            title: title,
            style: .done,
            target: self,
            action: #selector(UIResponder.resignFirstResponder)
        )
        doneButton.setTitleTextAttributes(
            [.font: UIFont.systemFont(ofSize: 16, weight: .semibold)],
            for: .normal
        )

        toolbar.items = [flexibleSpace, doneButton]
        inputAccessoryView = toolbar
    }
}

extension UIViewController {
    /// Adds the "Done" keyboard accessory to every supplied text field.
    func addKeyboardDoneButton(to textFields: [UITextField], title: String = "Done") {
        textFields.forEach { $0.addKeyboardDoneButton(title: title) }
    }
}
