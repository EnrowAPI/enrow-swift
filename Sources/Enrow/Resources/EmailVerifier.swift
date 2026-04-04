import Foundation

public class EmailVerifier {
    private let http: HTTPClient

    init(http: HTTPClient) {
        self.http = http
    }

    public func single(_ params: VerifySingleParams) async throws -> VerifySingleResult {
        try await http.post(path: "/email/verify/single", body: params)
    }

    public func get(_ id: String) async throws -> VerifySingleResult {
        try await http.get(path: "/email/verify/single?id=\(id)")
    }

    public func bulk(_ params: VerifyBulkParams) async throws -> VerifyBulkResponse {
        try await http.post(path: "/email/verify/bulk", body: params)
    }

    public func getBulk(_ id: String) async throws -> VerifyBulkResult {
        try await http.get(path: "/email/verify/bulk?id=\(id)")
    }
}
