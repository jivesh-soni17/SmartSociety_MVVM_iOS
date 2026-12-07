import Foundation
import UIKit

final class BillingViewModel: BaseViewModel {
    
    private(set) var bills: [MaintenanceBillModel] = []
    private(set) var totalUnpaid: Double = 0.0
    
    var onBillsLoaded: (() -> Void)?
    var onInitiateRazorpayPayment: ((String, Double) -> Void)?
    
    func fetchBills() {
        guard let society = SessionManager.shared.currentSociety else { return }
        
        setState(.loading)
        let endpoint = AppAPIEndpoint.getBills(societyId: society.societyId, unitId: society.unitId)
        
        NetworkManager.shared.request(endpoint: endpoint, responseType: BillsResponse.self) { [weak self] result in
            guard let self = self else { return }
            
            switch result {
            case .success(let response):
                self.bills = response.bills ?? []
                self.totalUnpaid = response.totalUnpaidAmount ?? 0.0
                self.setState(self.bills.isEmpty ? .empty : .success)
                self.onBillsLoaded?()
                
            case .failure(let error):
                self.setState(.error(error.localizedDescription))
            }
        }
    }
    
    func payBill(bill: MaintenanceBillModel, from viewController: UIViewController) {
        guard let user = SessionManager.shared.currentUser else { return }
        
        setState(.loading)
        
        let order = PaymentOrderDetails(
            orderId: "order_\(bill.billId)",
            invoiceNumber: bill.billTitle,
            amount: bill.billAmount,
            description: "Maintenance Bill for \(bill.billMonth)",
            customerName: user.userName,
            customerEmail: user.userEmail ?? "user@smartsociety.com",
            customerPhone: user.userMobile
        )
        
        PaymentGatewayManager.shared.delegate = self
        PaymentGatewayManager.shared.initiatePayment(from: viewController, order: order, gatewayType: .razorpay)
        setState(.idle)
    }
}

// MARK: - PaymentGatewayDelegate
extension BillingViewModel: PaymentGatewayDelegate {
    func paymentDidSucceed(paymentId: String, orderId: String) {
        setState(.success)
        onInitiateRazorpayPayment?(paymentId, 0.0)
        fetchBills()
    }
    
    func paymentDidFail(errorCode: Int, errorMessage: String) {
        setState(.error(errorMessage))
    }
}
