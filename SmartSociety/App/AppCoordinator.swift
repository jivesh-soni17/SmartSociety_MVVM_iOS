import UIKit

final class AppCoordinator {
    static let shared = AppCoordinator()
    
    var window: UIWindow?
    
    private init() {}
    
    func start(window: UIWindow) {
        self.window = window
        
        if SessionManager.shared.isLoggedIn {
            showMainDashboard()
        } else {
            showLoginFlow()
        }

        // Install the root controller before presenting the window to avoid an empty frame.
        window.makeKeyAndVisible()
    }
    
    func showLoginFlow() {
        let loginVC = LoginViewController()
        let nav = UINavigationController(rootViewController: loginVC)
        nav.navigationBar.prefersLargeTitles = false
        window?.rootViewController = nav
    }
    
    func showMainDashboard() {
        let dashboardVC = DashboardViewController()
        let nav = UINavigationController(rootViewController: dashboardVC)
        nav.navigationBar.prefersLargeTitles = false
        window?.rootViewController = nav
    }
    
    func navigateTo(feature: DashboardMenuAction, from viewController: UIViewController) {
        switch feature {
        case .visitors:
            let vc = VisitorViewController()
            viewController.navigationController?.pushViewController(vc, animated: true)
            
        case .bills:
            let vc = BillsViewController()
            viewController.navigationController?.pushViewController(vc, animated: true)
            
        case .chat:
            let societyId = SessionManager.shared.currentSociety?.societyId ?? "general"
            let vc = ChatRoomViewController(roomId: "society_\(societyId)", title: "Society Discussion")
            viewController.navigationController?.pushViewController(vc, animated: true)
            
        case .faceAttendance:
            let vc = FaceScanViewController()
            viewController.navigationController?.pushViewController(vc, animated: true)
            
        case .tracking, .liveDeliveries:
            let vc = LiveDeliveryTrackingViewController()
            viewController.navigationController?.pushViewController(vc, animated: true)
            
        case .amazonParcels:
            let vc = ParcelHubViewController()
            viewController.navigationController?.pushViewController(vc, animated: true)
            
        case .sos:
            let vc = SOSViewController()
            viewController.navigationController?.pushViewController(vc, animated: true)
            
        case .timeline:
            let vc = TimelineViewController()
            viewController.navigationController?.pushViewController(vc, animated: true)
            
        case .complaints:
            let vc = ComplaintsViewController()
            viewController.navigationController?.pushViewController(vc, animated: true)
            
        default:
            let alert = UIAlertController(title: "Coming Soon", message: "\(feature.rawValue.capitalized) feature will be available in the upcoming update.", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            viewController.present(alert, animated: true)
        }
    }
}
