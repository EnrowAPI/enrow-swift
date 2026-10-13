import Foundation

public class Enrow {
    public let email: EmailFinder
    public let verify: EmailVerifier
    public let phone: PhoneFinder
    public let account: AccountResource

    /// - Parameters:
    ///   - apiKey: Your API key, sent in the `x-api-key` header.
    ///   - baseURL: The API base URL.
    ///   - session: The `URLSession` the requests go through.
    public init(apiKey: String, baseURL: String = "https://api.enrow.io", session: URLSession = .shared) {
        let http = HTTPClient(apiKey: apiKey, baseURL: baseURL, session: session)
        self.email = EmailFinder(http: http)
        self.verify = EmailVerifier(http: http)
        self.phone = PhoneFinder(http: http)
        self.account = AccountResource(http: http)
    }
}
