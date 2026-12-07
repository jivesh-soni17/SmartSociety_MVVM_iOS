import UIKit
import Razorpay

public enum PaymentGatewayType {
    case razorpay
    case upiDirect(app: UPIApp)
    case applePay
}

public enum UPIApp: String {
    case googlePay = "tez://"
    case phonePe = "phonepe://"
    case paytm = "paytmmp://"
    case bhim = "upi://"
}

public struct PaymentOrderDetails {
    public let orderId: String
    public let invoiceNumber: String
    public let amount: Double
    public let currency: String
    public let description: String
    public let customerName: String
    public let customerEmail: String
    public let customerPhone: String
    public let merchantKey: String
    public let themeColorHex: String
    
    public init(
        orderId: String,
        invoiceNumber: String,
        amount: Double,
        currency: String = "INR",
        description: String,
        customerName: String,
        customerEmail: String,
        customerPhone: String,
        merchantKey: String = "rzp_test_sample_key",
        themeColorHex: String = "#1E3A8A"
    ) {
        self.orderId = orderId
        self.invoiceNumber = invoiceNumber
        self.amount = amount
        self.currency = currency
        self.description = description
        self.customerName = customerName
        self.customerEmail = customerEmail
        self.customerPhone = customerPhone
        self.merchantKey = merchantKey
        self.themeColorHex = themeColorHex
    }
}

public protocol PaymentGatewayDelegate: AnyObject {
    func paymentDidSucceed(paymentId: String, orderId: String)
    func paymentDidFail(errorCode: Int, errorMessage: String)
}

public final class PaymentGatewayManager: NSObject {
    
    public static let shared = PaymentGatewayManager()
    
    public weak var delegate: PaymentGatewayDelegate?
    private var razorpay: RazorpayCheckout?
    
    private override init() {
        super.init()
    }
    
    public func initiatePayment(
        from viewController: UIViewController,
        order: PaymentOrderDetails,
        gatewayType: PaymentGatewayType = .razorpay
    ) {
        switch gatewayType {
        case .razorpay:
            startRazorpayCheckout(from: viewController, order: order)
            
        case .upiDirect(let app):
            openUPIDirectApp(app: app, order: order)
            
        case .applePay:
            // Placeholder for Apple Pay PassKit request
            delegate?.paymentDidFail(errorCode: 501, errorMessage: "Apple Pay configuration required in entitlements.")
        }
    }
    
    private func startRazorpayCheckout(from viewController: UIViewController, order: PaymentOrderDetails) {
        razorpay = RazorpayCheckout.initWithKey(order.merchantKey, andDelegate: self)
        
        let amountInPaisa = Int(order.amount * 100)
        let options: [String: Any] = [
            "amount": amountInPaisa,
            "currency": order.currency,
            "description": order.description,
            "order_id": order.orderId,
            "name": "Smart Society",
            "prefill": [
                "contact": order.customerPhone,
                "email": order.customerEmail
            ],
            "theme": [
                "color": order.themeColorHex
            ]
        ]
        
        razorpay?.open(options, displayController: viewController)
    }
    
    private func openUPIDirectApp(app: UPIApp, order: PaymentOrderDetails) {
        let upiString = "\(app.rawValue)pay?pa=society@upi&pn=SmartSociety&am=\(order.amount)&cu=INR&tn=\(order.description)"
        guard let url = URL(string: upiString), UIApplication.shared.canOpenURL(url) else {
            delegate?.paymentDidFail(errorCode: 404, errorMessage: "Requested UPI app is not installed on device.")
            return
        }
        UIApplication.shared.open(url, options: [:], completionHandler: nil)
    }
}

// MARK: - RazorpayPaymentCompletionProtocol
extension PaymentGatewayManager: RazorpayPaymentCompletionProtocol {
    public func onPaymentSuccess(_ payment_id: String, andData response: [AnyHashable : Any]) {
        let orderId = (response["razorpay_order_id"] as? String) ?? ""
        delegate?.paymentDidSucceed(paymentId: payment_id, orderId: orderId)
    }
    
    public func onPaymentError(_ code: Int32, description str: String, andData response: [AnyHashable : Any]) {
        delegate?.paymentDidFail(errorCode: Int(code), errorMessage: str)
    }
    
    public func onPaymentSuccess(_ payment_id: String) {
        delegate?.paymentDidSucceed(paymentId: payment_id, orderId: "")
    }
    
    public func onPaymentError(_ code: Int32, description str: String) {
        delegate?.paymentDidFail(errorCode: Int(code), errorMessage: str)
    }
}
