import Foundation

enum NetworkError: LocalizedError {
    case invalidURL
    case noInternetConnection
    case serverError(statusCode: Int, message: String?)
    case decodingError(Error)
    case unauthorized
    case requestFailed(String)
    case encryptionFailed
    case decryptionFailed
    case emptyResponse
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "The request URL is invalid."
        case .noInternetConnection:
            return "No Internet Connection available. Please check your network."
        case .serverError(let statusCode, let message):
            return message ?? "Server error occurred with status code \(statusCode)."
        case .decodingError(let error):
            return "Failed to parse data: \(error.localizedDescription)"
        case .unauthorized:
            return "Session expired or unauthorized. Please log in again."
        case .requestFailed(let message):
            return message
        case .encryptionFailed:
            return "Failed to encrypt payload."
        case .decryptionFailed:
            return "Failed to decrypt server response."
        case .emptyResponse:
            return "Server returned an empty response."
        }
    }
}
