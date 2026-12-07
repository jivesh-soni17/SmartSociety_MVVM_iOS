import Foundation
import Alamofire

// Generic Base Response Wrapper
struct BaseApiResponse<T: Codable>: Codable {
    let status: String?
    let message: String?
    let data: T?
    
    var isSuccess: Bool {
        return status == "200" || status == "1"
    }
}

struct EmptyData: Codable {}

final class NetworkManager {
    static let shared = NetworkManager()
    
    private let session: Session
    
    private init() {
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = 30
        configuration.timeoutIntervalForResource = 60
        self.session = Session(configuration: configuration)
    }
    
    /// Async/Await Generic Request Method
    func request<T: Codable>(endpoint: APIEndpointProtocol, responseType: T.Type) async throws -> T {
        return try await withCheckedThrowingContinuation { continuation in
            self.executeRequest(endpoint: endpoint) { result in
                switch result {
                case .success(let data):
                    do {
                        let decoded = try JSONDecoder().decode(T.self, from: data)
                        continuation.resume(returning: decoded)
                    } catch {
                        print("❌ [Decoding Error] Endpoint: \(endpoint.path) - \(error)")
                        continuation.resume(throwing: NetworkError.decodingError(error))
                    }
                case .failure(let error):
                    continuation.resume(throwing: error)
                }
            }
        }
    }
    
    /// Completion Handler Generic Request Method
    func request<T: Codable>(endpoint: APIEndpointProtocol, responseType: T.Type, completion: @escaping (Result<T, NetworkError>) -> Void) {
        self.executeRequest(endpoint: endpoint) { result in
            switch result {
            case .success(let data):
                do {
                    let decoded = try JSONDecoder().decode(T.self, from: data)
                    completion(.success(decoded))
                } catch {
                    print("❌ [Decoding Error] Endpoint: \(endpoint.path) - \(error)")
                    completion(.failure(NetworkError.decodingError(error)))
                }
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    
    /// Core Request Execution with AES Encryption support
    private func executeRequest(endpoint: APIEndpointProtocol, completion: @escaping (Result<Data, NetworkError>) -> Void) {
        let baseURL = endpoint.customBaseURL ?? EnvironmentConfig.shared.baseURL
        guard let url = URL(string: baseURL + endpoint.path) else {
            completion(.failure(.invalidURL))
            return
        }
        
        var requestHeaders: HTTPHeaders = []
        if let headers = endpoint.headers {
            for (k, v) in headers {
                requestHeaders.add(name: k, value: v)
            }
        }
        
        var finalParameters: [String: Any] = endpoint.parameters ?? [:]
        
        // Handle encryption if endpoint requires it
        if endpoint.isEncrypted {
            if let jsonData = try? JSONSerialization.data(withJSONObject: finalParameters, options: []),
               let jsonString = String(data: jsonData, encoding: .utf8),
               let encryptedString = AESEncryption.shared.encrypt(string: jsonString) {
                finalParameters = ["data": encryptedString]
            }
        }
        
        #if DEBUG
        print("🌐 [Network Request] URL: \(url.absoluteString)")
        print("📦 [Parameters]: \(endpoint.parameters ?? [:])")
        #endif
        
        session.request(
            url,
            method: endpoint.method.alamofireMethod,
            parameters: finalParameters,
            encoding: URLEncoding.default,
            headers: requestHeaders
        ).validate().responseData { response in
            switch response.result {
            case .success(let data):
                // If encrypted response, decrypt first
                if endpoint.isEncrypted {
                    if let rawResponseString = String(data: data, encoding: .utf8),
                       let decryptedString = AESEncryption.shared.decrypt(base64String: rawResponseString),
                       let decryptedData = decryptedString.data(using: .utf8) {
                        #if DEBUG
                        print("✅ [Decrypted Response]: \(decryptedString.prefix(300))...")
                        #endif
                        completion(.success(decryptedData))
                        return
                    }
                }
                
                #if DEBUG
                if let str = String(data: data, encoding: .utf8) {
                    print("✅ [Raw Response]: \(str.prefix(300))...")
                }
                #endif
                completion(.success(data))
                
            case .failure(let afError):
                print("❌ [Network Failure]: \(afError.localizedDescription)")
                if let underlying = afError.underlyingError as? URLError, underlying.code == .notConnectedToInternet {
                    completion(.failure(.noInternetConnection))
                } else if let statusCode = response.response?.statusCode {
                    completion(.failure(.serverError(statusCode: statusCode, message: afError.localizedDescription)))
                } else {
                    completion(.failure(.requestFailed(afError.localizedDescription)))
                }
            }
        }
    }
}
