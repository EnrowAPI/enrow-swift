import Foundation

public class ReverseEmailResource {
    private let http: HTTPClient

    init(http: HTTPClient) {
        self.http = http
    }

    public func find(_ params: ReverseEmailParams) async throws -> ReverseEmailResult {
        try await http.post(path: "/reverse-email/single", body: params)
    }

    public func get(_ id: String) async throws -> ReverseEmailResult {
        try await http.get(path: "/reverse-email/single/\(id)")
    }

    public func findBulk(_ params: ReverseEmailBulkParams) async throws -> ReverseEmailBulkResponse {
        try await http.post(path: "/reverse-email/bulk", body: params)
    }

    public func getBulk(_ id: String) async throws -> ReverseEmailBulkResult {
        try await http.get(path: "/reverse-email/bulk/\(id)")
    }
}
