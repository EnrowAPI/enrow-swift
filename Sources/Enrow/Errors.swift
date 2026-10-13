import Foundation

public enum EnrowError: Error, LocalizedError, Equatable {
    /// 401: API key missing or invalid (or the account can't use this feature).
    case authentication(message: String)
    /// 402: not enough credits.
    case insufficientBalance(message: String)
    /// 429: too many requests.
    case rateLimit(message: String)
    /// Any other error status (400, 500…), with the `message` of the response.
    case api(status: Int, message: String)

    public var errorDescription: String? {
        switch self {
        case .authentication(let message): return "Authentication failed: \(message)"
        case .insufficientBalance(let message): return "Insufficient credits: \(message)"
        case .rateLimit(let message): return "Rate limit exceeded: \(message)"
        case .api(let status, let message): return "API error (\(status)): \(message)"
        }
    }
}
