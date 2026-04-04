import Foundation

public class EmailFinder {
    private let http: HTTPClient

    init(http: HTTPClient) {
        self.http = http
    }

    public func find(_ params: EmailFindParams) async throws -> EmailFindResult {
        try await http.post(path: "/email/find/single", body: params)
    }

    public func get(_ id: String) async throws -> EmailFindResult {
        try await http.get(path: "/email/find/single?id=\(id)")
    }

    public func findBulk(_ params: EmailFindBulkParams) async throws -> EmailFindBulkResponse {
        try await http.post(path: "/email/find/bulk", body: params)
    }

    public func getBulk(_ id: String) async throws -> EmailFindBulkResult {
        try await http.get(path: "/email/find/bulk?id=\(id)")
    }
}
