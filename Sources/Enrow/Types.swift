import Foundation

public struct Company: Codable {
    public let name: String
    public let domain: String
}

// MARK: - Email Finder

public struct EmailFindParams: Encodable {
    public var companyDomain: String?
    public var companyName: String?
    public var fullname: String?
    public var custom: String?
    public var settings: SearchSettings?

    public init(companyDomain: String? = nil, companyName: String? = nil, fullname: String? = nil, custom: String? = nil, settings: SearchSettings? = nil) {
        self.companyDomain = companyDomain
        self.companyName = companyName
        self.fullname = fullname
        self.custom = custom
        self.settings = settings
    }
}

public struct SearchSettings: Codable {
    public var countryCode: String?
    public var retrieveGender: Bool?
    public var webhook: String?

    public init(countryCode: String? = nil, retrieveGender: Bool? = nil, webhook: String? = nil) {
        self.countryCode = countryCode
        self.retrieveGender = retrieveGender
        self.webhook = webhook
    }
}

public struct EmailFindResult: Decodable {
    public let id: String
    public let status: String
    public let email: String?
    public let qualification: String?
    public let firstName: String?
    public let lastName: String?
    public let company: Company?
    public let verified: Bool?
    public let creditsUsed: Double?
}

public struct EmailFindBulkParams: Encodable {
    public var searches: [EmailFindParams]
    public var settings: SearchSettings?

    public init(searches: [EmailFindParams], settings: SearchSettings? = nil) {
        self.searches = searches
        self.settings = settings
    }
}

public struct EmailFindBulkResponse: Decodable {
    public let batchId: String
    public let total: Int
    public let status: String
    public let creditsUsed: Double?
}

public struct EmailFindBulkResult: Decodable {
    public let batchId: String
    public let status: String
    public let total: Int
    public let completed: Int?
    public let creditsUsed: Double?
    public let results: [EmailFindResult]?
}

// MARK: - Email Verifier

public struct VerifySingleParams: Encodable {
    public var email: String
    public var settings: WebhookSettings?

    public init(email: String, settings: WebhookSettings? = nil) {
        self.email = email
        self.settings = settings
    }
}

public struct WebhookSettings: Codable {
    public var webhook: String?

    public init(webhook: String? = nil) {
        self.webhook = webhook
    }
}

public struct VerifyChecks: Decodable {
    public let syntaxValid: Bool
    public let domainValid: Bool
    public let mxFound: Bool
    public let smtpValid: Bool
    public let mailboxExists: Bool
}

public struct VerifyMetadata: Decodable {
    public let isDisposable: Bool
    public let isRole: Bool
    public let isFree: Bool
    public let isCatchAll: Bool
    public let provider: String
}

public struct VerifySingleResult: Decodable {
    public let id: String
    public let email: String
    public let qualification: String
    public let isDeliverable: Bool
    public let checks: VerifyChecks
    public let metadata: VerifyMetadata
    public let creditsUsed: Double
}

public struct VerifyBulkParams: Encodable {
    public var emails: [String]
    public var settings: WebhookSettings?

    public init(emails: [String], settings: WebhookSettings? = nil) {
        self.emails = emails
        self.settings = settings
    }
}

public struct VerifyBulkResponse: Decodable {
    public let batchId: String
    public let total: Int
    public let status: String
    public let creditsUsed: Double?
}

public struct VerifyBulkResult: Decodable {
    public let batchId: String
    public let status: String
    public let total: Int
    public let completed: Int?
    public let creditsUsed: Double?
    public let results: [VerifySingleResult]?
}

// MARK: - Phone Finder

public struct PhoneFindParams: Encodable {
    public var linkedinUrl: String?
    public var firstName: String?
    public var lastName: String?
    public var companyDomain: String?
    public var companyName: String?
    public var settings: WebhookSettings?

    public init(linkedinUrl: String? = nil, firstName: String? = nil, lastName: String? = nil, companyDomain: String? = nil, companyName: String? = nil, settings: WebhookSettings? = nil) {
        self.linkedinUrl = linkedinUrl
        self.firstName = firstName
        self.lastName = lastName
        self.companyDomain = companyDomain
        self.companyName = companyName
        self.settings = settings
    }
}

public struct PhoneFindResponse: Decodable {
    public let id: String
    public let status: String
    public let message: String?
}

public struct PhoneFindResult: Decodable {
    public let id: String
    public let qualification: String
    public let number: String?
    public let country: String?
}

public struct PhoneFindBulkParams: Encodable {
    public var searches: [PhoneFindParams]
    public var settings: WebhookSettings?

    public init(searches: [PhoneFindParams], settings: WebhookSettings? = nil) {
        self.searches = searches
        self.settings = settings
    }
}

public struct PhoneBulkResponse: Decodable {
    public let batchId: String
    public let total: Int
    public let status: String
}

public struct PhoneBulkResult: Decodable {
    public let batchId: String
    public let status: String
    public let total: Int
    public let results: [PhoneBulkItem]?
}

public struct PhoneBulkItem: Decodable {
    public let index: Int
    public let qualification: String
    public let number: String?
    public let country: String?
}

// MARK: - Reverse Email

public struct ReverseEmailParams: Encodable {
    public var email: String
    public var settings: WebhookSettings?

    public init(email: String, settings: WebhookSettings? = nil) {
        self.email = email
        self.settings = settings
    }
}

public struct ReverseEmailResult: Decodable {
    public let id: String
    public let status: String
    public let email: String?
    public let firstName: String?
    public let lastName: String?
    public let company: Company?
    public let linkedinUrl: String?
    public let creditsUsed: Double?
}

public struct ReverseEmailBulkEmail: Encodable {
    public var email: String

    public init(email: String) {
        self.email = email
    }
}

public struct ReverseEmailBulkParams: Encodable {
    public var emails: [ReverseEmailBulkEmail]
    public var settings: WebhookSettings?

    public init(emails: [ReverseEmailBulkEmail], settings: WebhookSettings? = nil) {
        self.emails = emails
        self.settings = settings
    }
}

public struct ReverseEmailBulkResponse: Decodable {
    public let id: String
    public let status: String
    public let total: Int
}

public struct ReverseEmailBulkResult: Decodable {
    public let id: String
    public let status: String
    public let total: Int
    public let completed: Int?
    public let creditsUsed: Double?
    public let results: [ReverseEmailBulkItem]?
}

public struct ReverseEmailBulkItem: Decodable {
    public let email: String
    public let status: String
    public let firstName: String?
    public let lastName: String?
    public let company: Company?
    public let linkedinUrl: String?
    public let index: Int
}

// MARK: - Account

public struct AccountInfo: Decodable {
    public let credits: Double
    public let webhooks: [String]?
}
