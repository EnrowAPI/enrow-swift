import Foundation

public class AccountResource {
    private let http: HTTPClient

    init(http: HTTPClient) {
        self.http = http
    }

    public func info() async throws -> AccountInfo {
        try await http.get(path: "/account/info")
    }
}
