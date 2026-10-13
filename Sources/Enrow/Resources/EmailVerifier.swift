import Foundation

public class EmailVerifier {
    private let http: HTTPClient

    init(http: HTTPClient) {
        self.http = http
    }

    /// Launches a single verification. The result comes from `get(_:)` with the returned `id`, or from a webhook.
    public func single(_ params: VerifySingleParams) async throws -> VerifySingleResponse {
        try await http.post("/email/verify/single", body: params)
    }

    /// Result of a single verification: `qualification` stays `ongoing` until it is finished.
    public func get(_ id: String) async throws -> VerifySingleResult {
        try await http.get("/email/verify/single", id: id)
    }

    /// Launches up to 5,000 verifications. The results come from `getBulk(_:)` with the returned `id`.
    public func bulk(_ params: VerifyBulkParams) async throws -> VerifyBulkResponse {
        try await http.post("/email/verify/bulk", body: params)
    }

    /// Results of a bulk verification: `general.status` stays `ongoing` until it is finished.
    public func getBulk(_ id: String) async throws -> VerifyBulkResult {
        try await http.get("/email/verify/bulk", id: id)
    }
}
