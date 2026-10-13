import Foundation

public class AccountResource {
    private let http: HTTPClient

    init(http: HTTPClient) {
        self.http = http
    }

    /// Credit balance and registered webhooks.
    public func info() async throws -> AccountInfo {
        try await http.get("/account/info")
    }
}
