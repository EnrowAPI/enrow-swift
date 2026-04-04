import Foundation

public class PhoneFinder {
    private let http: HTTPClient

    init(http: HTTPClient) {
        self.http = http
    }

    public func find(_ params: PhoneFindParams) async throws -> PhoneFindResponse {
        try await http.post(path: "/phone/single", body: params)
    }

    public func get(_ id: String) async throws -> PhoneFindResult {
        try await http.get(path: "/phone/single?id=\(id)")
    }

    public func findBulk(_ params: PhoneFindBulkParams) async throws -> PhoneBulkResponse {
        try await http.post(path: "/phone/bulk", body: params)
    }

    public func getBulk(_ id: String) async throws -> PhoneBulkResult {
        try await http.get(path: "/phone/bulk?id=\(id)")
    }
}
