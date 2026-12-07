import Foundation
import CryptoSwift

final class AESEncryption {
    static let shared = AESEncryption()
    
    private let defaultKey = "FincasysSocietySecretKey1234567" // 32 chars for AES-256
    private let defaultIV = "1234567890123456" // 16 chars for IV
    
    private init() {}
    
    /// Encrypt plain text using AES-CBC-256
    func encrypt(string: String, customKey: String? = nil, customIV: String? = nil) -> String? {
        guard let data = string.data(using: .utf8) else { return nil }
        let keyBytes = Array((customKey ?? defaultKey).utf8)
        let ivBytes = Array((customIV ?? defaultIV).utf8)
        
        do {
            let aes = try AES(key: keyBytes, blockMode: CBC(iv: ivBytes), padding: .pkcs7)
            let encryptedBytes = try aes.encrypt([UInt8](data))
            return Data(encryptedBytes).base64EncodedString()
        } catch {
            print("❌ [AESEncryption] Encrypt Error: \(error.localizedDescription)")
            return nil
        }
    }
    
    /// Decrypt base64 encrypted text using AES-CBC-256
    func decrypt(base64String: String, customKey: String? = nil, customIV: String? = nil) -> String? {
        guard let data = Data(base64Encoded: base64String) else { return nil }
        let keyBytes = [UInt8]((customKey ?? defaultKey).utf8)
        let ivBytes = [UInt8]((customIV ?? defaultIV).utf8)
        
        do {
            let aes = try AES(key: keyBytes, blockMode: CBC(iv: ivBytes), padding: .pkcs7)
            let decryptedBytes = try aes.decrypt([UInt8](data))
            return String(data: Data(decryptedBytes), encoding: .utf8)
        } catch {
            print("❌ [AESEncryption] Decrypt Error: \(error.localizedDescription)")
            return nil
        }
    }
}
