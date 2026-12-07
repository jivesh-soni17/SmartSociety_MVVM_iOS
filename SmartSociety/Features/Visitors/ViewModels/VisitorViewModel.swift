import Foundation

final class VisitorViewModel: BaseViewModel {
    
    private(set) var visitors: [VisitorModel] = []
    var onDataUpdated: (() -> Void)?
    var onApprovalCompleted: ((String) -> Void)?
    
    func fetchVisitors() {
        guard let society = SessionManager.shared.currentSociety else { return }
        
        setState(.loading)
        
        let endpoint = AppAPIEndpoint.getVisitors(societyId: society.societyId, unitId: society.unitId, page: 1)
        NetworkManager.shared.request(endpoint: endpoint, responseType: VisitorListResponse.self) { [weak self] result in
            guard let self = self else { return }
            
            switch result {
            case .success(let response):
                if let list = response.visitors, !list.isEmpty {
                    self.visitors = list
                    self.setState(.success)
                } else {
                    self.visitors = []
                    self.setState(.empty)
                }
                self.onDataUpdated?()
                
            case .failure(let error):
                self.setState(.error(error.localizedDescription))
            }
        }
    }
    
    func approveVisitor(visitorId: String, isApproved: Bool) {
        setState(.loading)
        
        let statusString = isApproved ? "1" : "2"
        let endpoint = AppAPIEndpoint.approveVisitor(visitorId: visitorId, status: statusString, comment: nil)
        
        NetworkManager.shared.request(endpoint: endpoint, responseType: BaseApiResponse<String>.self) { [weak self] result in
            guard let self = self else { return }
            
            switch result {
            case .success:
                self.setState(.success)
                self.onApprovalCompleted?(isApproved ? "Visitor Approved" : "Visitor Denied")
                self.fetchVisitors()
                
            case .failure(let error):
                self.setState(.error(error.localizedDescription))
            }
        }
    }
    
    func createPreApprovedPass(name: String, phone: String, type: VisitorType, validDate: String) {
        guard let society = SessionManager.shared.currentSociety else { return }
        
        setState(.loading)
        let endpoint = AppAPIEndpoint.createPreApprovedPass(
            societyId: society.societyId,
            unitId: society.unitId,
            visitorName: name,
            phone: phone,
            type: type.rawValue,
            validDate: validDate
        )
        
        NetworkManager.shared.request(endpoint: endpoint, responseType: BaseApiResponse<String>.self) { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .success:
                self.setState(.success)
                self.onApprovalCompleted?("Pre-approved pass created successfully!")
                self.fetchVisitors()
            case .failure(let error):
                self.setState(.error(error.localizedDescription))
            }
        }
    }
}
