import Foundation

enum MessageType: String, Codable {
    case text = "text"
    case image = "image"
    case audio = "audio"
    case document = "document"
}

struct ChatMessage: Codable {
    let messageId: String
    let senderId: String
    let senderName: String
    let messageText: String?
    let mediaUrl: String?
    let messageType: MessageType
    let timestamp: Double
    let isRead: Bool
    
    var isFromCurrentUser: Bool {
        return senderId == (SessionManager.shared.currentUser?.userId ?? "")
    }
}
