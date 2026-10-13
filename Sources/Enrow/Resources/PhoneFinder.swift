import Foundation

public class PhoneFinder {
    private let http: HTTPClient

    init(http: HTTPClient) {
        self.http = http
    }

    /// Launches a single search. The result comes from `get(_:)` with the returned `id`, or from a webhook.
    public func find(_ params: PhoneFindParams) async throws -> PhoneFindResponse {
        try await http.post("/phone/single", body: params)
    }

    /// Result of a single search: `qualification` stays `ongoing` until it is finished.
    public func get(_ id: String) async throws -> PhoneFindResult {
        try await http.get("/phone/single", id: id)
    }

    /// Launches up to 3,000 searches. The results come from `getBulk(_:)` with the returned `id`.
    public func findBulk(_ params: PhoneFindBulkParams) async throws -> PhoneBulkResponse {
        try await http.post("/phone/bulk", body: params)
    }

    /// Results of a bulk search: `general.status` stays `ongoing` until it is finished.
    public func getBulk(_ id: String) async throws -> PhoneBulkResult {
        try await http.get("/phone/bulk", id: id)
    }
}
