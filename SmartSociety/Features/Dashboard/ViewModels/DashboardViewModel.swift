import Foundation

final class DashboardViewModel: BaseViewModel {
    
    private(set) var banners: [BannerSliderItem] = []
    private(set) var allMenuItems: [DashboardMenuItem] = []
    private(set) var filteredMenuItems: [DashboardMenuItem] = []
    private(set) var pendingVisitorCount: Int = 0
    private(set) var unpaidBillAmount: Double = 0.0
    
    var onDataUpdated: (() -> Void)?
    var onNavigateToFeature: ((DashboardMenuAction) -> Void)?
    
    override init() {
        super.init()
        setupDefaultMenuItems()
    }
    
    private func setupDefaultMenuItems() {
        // Fallback offline / default quick menus
        self.allMenuItems = [
            DashboardMenuItem(menuId: "1", menuTitle: "Visitors", menuIconUrl: nil, systemIconName: "person.crop.circle.badge.checkmark", actionKey: .visitors, badgeCount: 2),
            DashboardMenuItem(menuId: "2", menuTitle: "Live Deliveries", menuIconUrl: nil, systemIconName: "takeoutbag.and.cup.and.straw.fill", actionKey: .liveDeliveries, badgeCount: 1),
            DashboardMenuItem(menuId: "3", menuTitle: "Amazon Hub", menuIconUrl: nil, systemIconName: "shippingbox.fill", actionKey: .amazonParcels, badgeCount: 2),
            DashboardMenuItem(menuId: "4", menuTitle: "Maintenance", menuIconUrl: nil, systemIconName: "creditcard.fill", actionKey: .bills, badgeCount: 1),
            DashboardMenuItem(menuId: "5", menuTitle: "Face Biometric", menuIconUrl: nil, systemIconName: "faceid", actionKey: .faceAttendance, badgeCount: 0),
            DashboardMenuItem(menuId: "6", menuTitle: "Live Tracking", menuIconUrl: nil, systemIconName: "location.fill", actionKey: .tracking, badgeCount: 0),
            DashboardMenuItem(menuId: "7", menuTitle: "Society Chat", menuIconUrl: nil, systemIconName: "bubble.left.and.bubble.right.fill", actionKey: .chat, badgeCount: 0),
            DashboardMenuItem(menuId: "8", menuTitle: "Emergency SOS", menuIconUrl: nil, systemIconName: "exclamationmark.triangle.fill", actionKey: .sos, badgeCount: 0),
            DashboardMenuItem(menuId: "9", menuTitle: "Complaints", menuIconUrl: nil, systemIconName: "wrench.and.screwdriver.fill", actionKey: .complaints, badgeCount: 0),
            DashboardMenuItem(menuId: "10", menuTitle: "Timeline", menuIconUrl: nil, systemIconName: "photo.on.rectangle.angled", actionKey: .timeline, badgeCount: 0)
        ]
        self.filteredMenuItems = allMenuItems
    }
    
    func fetchDashboardData() {
        guard let user = SessionManager.shared.currentUser,
              let society = SessionManager.shared.currentSociety else {
            return
        }
        
        setState(.loading)
        
        let endpoint = AppAPIEndpoint.getDashboard(societyId: society.societyId, unitId: society.unitId, userId: user.userId)
        NetworkManager.shared.request(endpoint: endpoint, responseType: DashboardResponse.self) { [weak self] result in
            guard let self = self else { return }
            
            switch result {
            case .success(let response):
                if let banners = response.banners, !banners.isEmpty {
                    self.banners = banners
                }
                if let menus = response.menuGrid, !menus.isEmpty {
                    self.allMenuItems = menus
                    self.filteredMenuItems = menus
                }
                self.pendingVisitorCount = response.pendingVisitorCount ?? 0
                self.unpaidBillAmount = response.unpaidBillAmount ?? 0.0
                
                self.setState(.success)
                self.onDataUpdated?()
                
            case .failure:
                // Fallback to local default menus gracefully
                self.setState(.success)
                self.onDataUpdated?()
            }
        }
    }
    
    func searchMenu(query: String) {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            filteredMenuItems = allMenuItems
        } else {
            filteredMenuItems = allMenuItems.filter {
                $0.menuTitle.localizedCaseInsensitiveContains(trimmed)
            }
        }
        onDataUpdated?()
    }
    
    func handleMenuSelection(at index: Int) {
        guard index < filteredMenuItems.count else { return }
        let selectedItem = filteredMenuItems[index]
        onNavigateToFeature?(selectedItem.actionKey)
    }
}
