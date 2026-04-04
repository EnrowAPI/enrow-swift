import Foundation

public class Enrow {
    public let email: EmailFinder
    public let verify: EmailVerifier
    public let phone: PhoneFinder
    public let reverseEmail: ReverseEmailResource
    public let account: AccountResource

    public init(apiKey: String, baseURL: String = "https://api.enrow.io") {
        let http = HTTPClient(apiKey: apiKey, baseURL: baseURL)
        self.email = EmailFinder(http: http)
        self.verify = EmailVerifier(http: http)
        self.phone = PhoneFinder(http: http)
        self.reverseEmail = ReverseEmailResource(http: http)
        self.account = AccountResource(http: http)
    }
}
