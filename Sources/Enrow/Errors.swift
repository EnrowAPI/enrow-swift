import Foundation

public enum EnrowError: Error, LocalizedError {
    case authentication(message: String)
    case insufficientBalance(message: String)
    case rateLimit(message: String)
    case api(status: Int, error: String, message: String)

    public var errorDescription: String? {
        switch self {
        case .authentication(let message): return "Authentication failed: \(message)"
        case .insufficientBalance(let message): return "Insufficient balance: \(message)"
        case .rateLimit(let message): return "Rate limit exceeded: \(message)"
        case .api(let status, _, let message): return "API error (\(status)): \(message)"
        }
    }
}
