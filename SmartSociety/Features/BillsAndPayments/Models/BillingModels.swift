import Foundation

enum BillPaymentStatus: String, Codable {
    case unpaid = "0"
    case paid = "1"
    case pending = "2"
    
    var title: String {
        switch self {
        case .unpaid: return "Unpaid"
        case .paid: return "Paid"
        case .pending: return "Processing"
        }
    }
}

struct MaintenanceBillModel: Codable {
    let billId: String
    let billTitle: String
    let billMonth: String
    let billAmount: Double
    let dueDate: String
    let billStatus: BillPaymentStatus
    let receiptUrl: String?
    let penaltyAmount: Double?
    
    enum CodingKeys: String, CodingKey {
        case billId = "bill_id"
        case billTitle = "bill_name"
        case billMonth = "bill_month"
        case billAmount = "bill_amount"
        case dueDate = "due_date"
        case billStatus = "payment_status"
        case receiptUrl = "receipt_pdf"
        case penaltyAmount = "late_penalty"
    }
}

struct BillsResponse: Codable {
    let status: String?
    let message: String?
    let bills: [MaintenanceBillModel]?
    let totalUnpaidAmount: Double?
    
    enum CodingKeys: String, CodingKey {
        case status
        case message
        case bills = "bill_list"
        case totalUnpaidAmount = "total_unpaid"
    }
}
