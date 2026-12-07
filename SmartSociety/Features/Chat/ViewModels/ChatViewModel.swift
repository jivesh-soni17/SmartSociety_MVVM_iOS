import Foundation
import FirebaseFirestore

final class ChatViewModel: BaseViewModel {
    
    let roomId: String
    private(set) var messages: [ChatMessage] = []
    private var listenerRegistration: ListenerRegistration?
    
    var onMessagesUpdated: (() -> Void)?
    
    init(roomId: String) {
        self.roomId = roomId
        super.init()
    }
    
    deinit {
        listenerRegistration?.remove()
    }
    
    func startListeningToMessages() {
        setState(.loading)
        
        let db = Firestore.firestore()
        listenerRegistration = db.collection("chat_rooms")
            .document(roomId)
            .collection("messages")
            .order(by: "timestamp", descending: false)
            .addSnapshotListener { [weak self] snapshot, error in
                guard let self = self else { return }
                
                if let error = error {
                    self.setState(.error(error.localizedDescription))
                    return
                }
                
                guard let documents = snapshot?.documents else {
                    self.messages = []
                    self.setState(.empty)
                    return
                }
                
                self.messages = documents.compactMap { doc -> ChatMessage? in
                    let data = doc.data()
                    guard let senderId = data["senderId"] as? String,
                          let senderName = data["senderName"] as? String,
                          let typeRaw = data["messageType"] as? String,
                          let type = MessageType(rawValue: typeRaw),
                          let timestamp = data["timestamp"] as? Double else {
                        return nil
                    }
                    
                    return ChatMessage(
                        messageId: doc.documentID,
                        senderId: senderId,
                        senderName: senderName,
                        messageText: data["messageText"] as? String,
                        mediaUrl: data["mediaUrl"] as? String,
                        messageType: type,
                        timestamp: timestamp,
                        isRead: data["isRead"] as? Bool ?? false
                    )
                }
                
                self.setState(self.messages.isEmpty ? .empty : .success)
                self.onMessagesUpdated?()
            }
    }
    
    func sendMessage(text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty,
              let user = SessionManager.shared.currentUser else {
            return
        }
        
        let messageData: [String: Any] = [
            "senderId": user.userId,
            "senderName": user.userName,
            "messageText": trimmed,
            "messageType": MessageType.text.rawValue,
            "timestamp": Date().timeIntervalSince1970,
            "isRead": false
        ]
        
        let db = Firestore.firestore()
        db.collection("chat_rooms")
            .document(roomId)
            .collection("messages")
            .addDocument(data: messageData)
    }
}
