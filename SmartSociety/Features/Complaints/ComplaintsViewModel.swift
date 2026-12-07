import Foundation

struct ComplaintModel: Codable {
    let complaintId: String
    let complaintTitle: String
    let complaintDescription: String
    let complaintCategory: String
    let complaintStatus: String // 0: Open, 1: In Progress, 2: Resolved
    let createdDate: String
    let photoUrl: String?
    
    enum CodingKeys: String, CodingKey {
        case complaintId = "complaint_id"
        case complaintTitle = "complaint_title"
        case complaintDescription = "complaint_desc"
        case complaintCategory = "category_name"
        case complaintStatus = "complaint_status"
        case createdDate = "created_date"
        case photoUrl = "complaint_image"
    }
}

struct ComplaintListResponse: Codable {
    let status: String?
    let message: String?
    let complaints: [ComplaintModel]?
    
    enum CodingKeys: String, CodingKey {
        case status
        case message
        case complaints = "complaint_list"
    }
}

final class ComplaintsViewModel: BaseViewModel {
    
    private(set) var complaints: [ComplaintModel] = []
    var onDataUpdated: (() -> Void)?
    var onComplaintSubmitted: ((String) -> Void)?
    
    func fetchComplaints() {
        guard let society = SessionManager.shared.currentSociety else { return }
        
        setState(.loading)
        let endpoint = AppAPIEndpoint.getComplaints(societyId: society.societyId, unitId: society.unitId)
        
        NetworkManager.shared.request(endpoint: endpoint, responseType: ComplaintListResponse.self) { [weak self] result in
            guard let self = self else { return }
            
            switch result {
            case .success(let response):
                self.complaints = response.complaints ?? []
                self.setState(self.complaints.isEmpty ? .empty : .success)
                self.onDataUpdated?()
                
            case .failure(let error):
                self.setState(.error(error.localizedDescription))
            }
        }
    }
    
    func submitComplaint(title: String, description: String, category: String) {
        guard let society = SessionManager.shared.currentSociety else { return }
        
        setState(.loading)
        let endpoint = AppAPIEndpoint.addComplaint(
            societyId: society.societyId,
            unitId: society.unitId,
            categoryId: category,
            title: title,
            description: description
        )
        
        NetworkManager.shared.request(endpoint: endpoint, responseType: BaseApiResponse<String>.self) { [weak self] result in
            guard let self = self else { return }
            self.setState(.success)
            self.onComplaintSubmitted?("Ticket created successfully! Society Admin notified.")
            self.fetchComplaints()
        }
    }
}
