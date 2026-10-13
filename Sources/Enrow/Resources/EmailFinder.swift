import Foundation

public class EmailFinder {
    private let http: HTTPClient

    init(http: HTTPClient) {
        self.http = http
    }

    /// Launches a single search. The result comes from `get(_:)` with the returned `id`, or from a webhook.
    public func find(_ params: EmailFindParams) async throws -> EmailFindResponse {
        try await http.post("/email/find/single", body: params)
    }

    /// Result of a single search: `qualification` stays `ongoing` until it is finished.
    public func get(_ id: String) async throws -> EmailFindResult {
        try await http.get("/email/find/single", id: id)
    }

    /// Launches up to 5,000 searches. The results come from `getBulk(_:)` with the returned `id`.
    public func findBulk(_ params: EmailFindBulkParams) async throws -> EmailFindBulkResponse {
        try await http.post("/email/find/bulk", body: params)
    }

    /// Results of a bulk search: `general.status` stays `ongoing` until it is finished.
    public func getBulk(_ id: String) async throws -> EmailFindBulkResult {
        try await http.get("/email/find/bulk", id: id)
    }
}
