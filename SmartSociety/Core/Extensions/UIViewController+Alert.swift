import UIKit
import Toast_Swift

extension UIViewController {
    func showAlert(title: String = AppConstants.appName, message: String, okTitle: String = "OK", okAction: (() -> Void)? = nil) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        let action = UIAlertAction(title: okTitle, style: .default) { _ in
            okAction?()
        }
        alert.addAction(action)
        present(alert, animated: true)
    }
    
    func showConfirmationAlert(title: String = "Confirmation", message: String, confirmTitle: String = "Yes", cancelTitle: String = "Cancel", onConfirm: @escaping () -> Void) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        let confirm = UIAlertAction(title: confirmTitle, style: .destructive) { _ in
            onConfirm()
        }
        let cancel = UIAlertAction(title: cancelTitle, style: .cancel)
        alert.addAction(cancel)
        alert.addAction(confirm)
        present(alert, animated: true)
    }
    
    func showToast(message: String) {
        self.view.makeToast(message, duration: 2.0, position: .bottom)
    }
}
