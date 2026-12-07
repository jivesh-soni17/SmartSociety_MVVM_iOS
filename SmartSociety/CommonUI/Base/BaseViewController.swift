import UIKit
import SkeletonView

class BaseViewController: UIViewController {
    
    private lazy var loadingActivityIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.color = .primaryBrand
        indicator.hidesWhenStopped = true
        indicator.translatesAutoresizingMaskIntoConstraints = false
        return indicator
    }()
    
    private lazy var loadingOverlayView: UIView = {
        let overlay = UIView()
        overlay.backgroundColor = UIColor.black.withAlphaComponent(0.25)
        overlay.translatesAutoresizingMaskIntoConstraints = false
        return overlay
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .appBackground
        setupUI()
        bindViewModel()
    }
    
    /// Override in subclass to layout subviews and styles
    func setupUI() {}
    
    /// Override in subclass to bind ViewModel state changes to UI
    func bindViewModel() {}
    
    /// Handle standard ViewState changes
    func handleStateChange(_ state: ViewState) {
        switch state {
        case .idle:
            hideLoading()
        case .loading:
            showLoading()
        case .success:
            hideLoading()
        case .error(let message):
            hideLoading()
            showToast(message: message)
        case .empty:
            hideLoading()
        }
    }
    
    func showLoading() {
        if loadingOverlayView.superview == nil {
            view.addSubview(loadingOverlayView)
            loadingOverlayView.addSubview(loadingActivityIndicator)
            
            NSLayoutConstraint.activate([
                loadingOverlayView.topAnchor.constraint(equalTo: view.topAnchor),
                loadingOverlayView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
                loadingOverlayView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
                loadingOverlayView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
                
                loadingActivityIndicator.centerXAnchor.constraint(equalTo: loadingOverlayView.centerXAnchor),
                loadingActivityIndicator.centerYAnchor.constraint(equalTo: loadingOverlayView.centerYAnchor)
            ])
        }
        loadingOverlayView.isHidden = false
        loadingActivityIndicator.startAnimating()
    }
    
    func hideLoading() {
        loadingActivityIndicator.stopAnimating()
        loadingOverlayView.isHidden = true
    }
}
