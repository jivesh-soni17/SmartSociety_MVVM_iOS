import Foundation

final class ParcelHubViewModel: BaseViewModel {
    
    private(set) var allParcels: [ParcelItemModel] = []
    private(set) var filteredParcels: [ParcelItemModel] = []
    var selectedFilterIndex: Int = 0 // 0: All, 1: At Gate/Locker, 2: Collected
    
    var onDataUpdated: (() -> Void)?
    var onParcelPreApproved: (() -> Void)?
    
    func fetchParcels() {
        guard let user = SessionManager.shared.currentUser,
              let society = SessionManager.shared.currentSociety else {
            loadMockParcels()
            return
        }
        
        setState(.loading)
        
        let endpoint = AppAPIEndpoint.getParcels(societyId: society.societyId, unitId: society.unitId)
        NetworkManager.shared.request(endpoint: endpoint, responseType: ParcelListResponse.self) { [weak self] result in
            guard let self = self else { return }
            
            switch result {
            case .success(let response):
                if let list = response.parcels, !list.isEmpty {
                    self.allParcels = list
                    self.applyFilter()
                    self.setState(.success)
                    self.onDataUpdated?()
                } else {
                    self.loadMockParcels()
                }
            case .failure:
                self.loadMockParcels()
            }
        }
    }
    
    private func loadMockParcels() {
        let p1 = ParcelItemModel(
            parcelId: "P-101",
            courierCompany: .amazon,
            trackingNumber: "TBA309182741000",
            senderDescription: "Amazon Prime Package (Apple AirPods Pro)",
            arrivalDate: "Today, 02:45 PM",
            lockerNumber: "Locker #04",
            lockerPickupPIN: "8421",
            status: .inDigitalLocker,
            guardReceivedTime: "02:45 PM by Guard Manoj"
        )
        
        let p2 = ParcelItemModel(
            parcelId: "P-102",
            courierCompany: .flipkart,
            trackingNumber: "FMPC009182312",
            senderDescription: "Clothing & Footwear Parcel",
            arrivalDate: "Today, 04:15 PM",
            lockerNumber: nil,
            lockerPickupPIN: "3910",
            status: .arrivedAtGuard,
            guardReceivedTime: "04:15 PM at Gate 1"
        )
        
        let p3 = ParcelItemModel(
            parcelId: "P-103",
            courierCompany: .bluedart,
            trackingNumber: "BD771829340",
            senderDescription: "Important Bank Documents (HDFC Bank)",
            arrivalDate: "Expected by 06:00 PM",
            lockerNumber: nil,
            lockerPickupPIN: "1194",
            status: .expected,
            guardReceivedTime: nil
        )
        
        let p4 = ParcelItemModel(
            parcelId: "P-104",
            courierCompany: .myntra,
            trackingNumber: "MYN-9910283",
            senderDescription: "Sneakers & Summer T-Shirt",
            arrivalDate: "Yesterday",
            lockerNumber: "Locker #12",
            lockerPickupPIN: "7761",
            status: .collected,
            guardReceivedTime: "Yesterday 05:00 PM"
        )
        
        self.allParcels = [p1, p2, p3, p4]
        self.applyFilter()
        self.setState(.success)
        self.onDataUpdated?()
    }
    
    func setFilter(index: Int) {
        selectedFilterIndex = index
        applyFilter()
        onDataUpdated?()
    }
    
    private func applyFilter() {
        switch selectedFilterIndex {
        case 1: // Active (Gate or Locker)
            filteredParcels = allParcels.filter { $0.status == .arrivedAtGuard || $0.status == .inDigitalLocker }
        case 2: // Expected
            filteredParcels = allParcels.filter { $0.status == .expected }
        case 3: // Collected
            filteredParcels = allParcels.filter { $0.status == .collected }
        default: // All
            filteredParcels = allParcels
        }
    }
    
    func preApproveParcel(courier: String, tracking: String, expectedDate: String) {
        guard let society = SessionManager.shared.currentSociety else {
            // Mock insertion
            let newParcel = ParcelItemModel(
                parcelId: "P-\(Int.random(in: 100...999))",
                courierCompany: ParcelCourierCompany(rawValue: courier.lowercased()) ?? .amazon,
                trackingNumber: tracking.isEmpty ? "TRK-\(Int.random(in: 10000...99999))" : tracking,
                senderDescription: "\(courier) Pre-Approved Delivery",
                arrivalDate: expectedDate,
                lockerNumber: nil,
                lockerPickupPIN: "\(Int.random(in: 1000...9999))",
                status: .expected,
                guardReceivedTime: nil
            )
            allParcels.insert(newParcel, at: 0)
            applyFilter()
            onParcelPreApproved?()
            onDataUpdated?()
            return
        }
        
        setState(.loading)
        let endpoint = AppAPIEndpoint.preApproveParcel(
            societyId: society.societyId,
            unitId: society.unitId,
            courierCompany: courier,
            trackingNumber: tracking,
            expectedDate: expectedDate
        )
        
        NetworkManager.shared.request(endpoint: endpoint, responseType: BaseApiResponse<EmptyData>.self) { [weak self] result in
            guard let self = self else { return }
            self.setState(.success)
            self.onParcelPreApproved?()
            self.fetchParcels()
        }
    }
    
    func markAsCollected(parcelId: String) {
        if let index = allParcels.firstIndex(where: { $0.parcelId == parcelId }) {
            allParcels[index].status = .collected
            applyFilter()
            onDataUpdated?()
        }
    }
}
