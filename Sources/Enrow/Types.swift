import Foundation

// Every search and verification is asynchronous: the POST answers with an `id`, the
// result comes from the matching GET (or from a webhook). Field names follow
// https://docs.enrow.io/api-reference. A field the API can leave out is optional.

// MARK: - Shared

/// Credits debited when a search or a verification is launched.
public struct CreditBreakdown: Decodable {
    /// Credits debited.
    public let amount: Double?
    /// `sub` (subscription), `paygo` (pay-as-you-go) or `mixed`.
    public let source: String?
    /// Split between subscription and pay-as-you-go credits.
    public let split: CreditSplit?
}

public struct CreditSplit: Decodable {
    public let fromSub: Double?
    public let fromPaygo: Double?
}

/// Settings of a request that only takes a webhook.
public struct WebhookSettings: Codable {
    /// URL notified by an HTTP POST once the request is finished.
    public var webhook: String?

    public init(webhook: String? = nil) {
        self.webhook = webhook
    }
}

/// Batch metadata (`general`) of the bulk GET endpoints.
public struct BulkGeneral: Decodable {
    /// Batch identifier.
    public let id: String
    /// `ongoing`, `completed` or `failed`.
    public let status: String
    /// The `custom` value sent with the batch, returned as-is.
    public let custom: JSONValue?
}

// MARK: - Email Finder

/// One email search: a full name and a company (`companyDomain` or `companyName`),
/// or a LinkedIn profile URL in `linkedinUrl` (single searches only).
public struct EmailFindParams: Encodable {
    /// Company domain or website (`"dundermifflin.com"`). This or `companyName` is required with a name.
    public var companyDomain: String?
    /// Company name (`"Dunder Mifflin"`). This or `companyDomain` is required with a name.
    public var companyName: String?
    /// Full name of the person. Required for a name + company search.
    public var fullname: String?
    /// LinkedIn profile URL, to search from the profile instead of a name and a company.
    /// Used only when the request is not a complete name + company search. Single searches only.
    public var linkedinUrl: String?
    /// Your own data (`["crm_id": "lead_001"]`), returned as-is in the result and the webhook.
    public var custom: JSONValue?
    /// Settings of a single search. In a bulk, set them on `EmailFindBulkParams`.
    public var settings: SearchSettings?

    public init(
        companyDomain: String? = nil,
        companyName: String? = nil,
        fullname: String? = nil,
        linkedinUrl: String? = nil,
        custom: JSONValue? = nil,
        settings: SearchSettings? = nil
    ) {
        self.companyDomain = companyDomain
        self.companyName = companyName
        self.fullname = fullname
        self.linkedinUrl = linkedinUrl
        self.custom = custom
        self.settings = settings
    }

    enum CodingKeys: String, CodingKey {
        case companyDomain = "company_domain"
        case companyName = "company_name"
        case fullname
        case linkedinUrl = "linkedin_url"
        case custom
        case settings
    }
}

public struct SearchSettings: Codable {
    /// ISO 3166 alpha-2 code of the country of the search (`US` by default). Helps with a company name.
    public var countryCode: String?
    /// Return the gender (`male` or `female`) of the person.
    public var retrieveGender: Bool?
    /// Return additional company information. Only effective when `countryCode` is `FR`.
    public var retrieveCompanyInfo: Bool?
    /// URL notified by an HTTP POST once the search (or the whole bulk) is finished.
    public var webhook: String?

    public init(
        countryCode: String? = nil,
        retrieveGender: Bool? = nil,
        retrieveCompanyInfo: Bool? = nil,
        webhook: String? = nil
    ) {
        self.countryCode = countryCode
        self.retrieveGender = retrieveGender
        self.retrieveCompanyInfo = retrieveCompanyInfo
        self.webhook = webhook
    }

    enum CodingKeys: String, CodingKey {
        case countryCode = "country_code"
        case retrieveGender = "retrieve_gender"
        case retrieveCompanyInfo = "retrieve_company_info"
        case webhook
    }
}

/// Answer of `POST /email/find/single`: the search runs in the background.
public struct EmailFindResponse: Decodable {
    /// Search id, for `EmailFinder.get(_:)`.
    public let id: String
    public let message: String?
    /// Credits debited at launch. The final cost is in the result.
    public let creditsUsed: Double?

    enum CodingKeys: String, CodingKey {
        case id
        case message
        case creditsUsed = "credits_used"
    }
}

/// Result of `GET /email/find/single`.
public struct EmailFindResult: Decodable {
    /// `valid` (email found), `invalid` (not found) or `ongoing` (still running: poll again or use a webhook).
    public let qualification: String
    /// The email found, when `qualification` is `valid`.
    public let email: String?
    /// Final cost of the search once refunds are applied. Absent while `ongoing`.
    public let creditsUsed: Double?
    /// Contact and company information. Absent while `ongoing`, and for a LinkedIn search without an email.
    public let info: EmailFindInfo?
    /// The `custom` value sent with the search, returned as-is.
    public let custom: JSONValue?
    /// Search from a LinkedIn profile URL only: `found`, `profile_not_found`, `no_current_company`,
    /// `email_not_found` or `lookup_failed`.
    public let linkedinStatus: String?
    /// Search from a LinkedIn profile URL only: the URL sent.
    public let linkedinUrl: String?

    enum CodingKeys: String, CodingKey {
        case qualification
        case email
        case creditsUsed = "credits_used"
        case info
        case custom
        case linkedinStatus = "linkedin_status"
        case linkedinUrl = "linkedin_url"
    }
}

public struct EmailFindInfo: Decodable {
    /// Full name as sent in the request.
    public let fullname: String?
    public let firstname: String?
    public let lastname: String?
    /// `male` or `female`, when `retrieveGender` was set.
    public let gender: String?
    public let companyDomain: String?
    public let companyName: String?
    /// Additional company data, when available.
    public let companyInfo: [String: JSONValue]?

    enum CodingKeys: String, CodingKey {
        case fullname
        case firstname
        case lastname
        case gender
        case companyDomain = "company_domain"
        case companyName = "company_name"
        case companyInfo
    }
}

public struct EmailFindBulkParams: Encodable {
    /// Up to 5,000 name + company searches.
    public var searches: [EmailFindParams]
    /// Your own data, returned as-is in `general.custom` of the result.
    public var custom: JSONValue?
    /// Settings of the whole bulk.
    public var settings: SearchSettings?

    public init(searches: [EmailFindParams], custom: JSONValue? = nil, settings: SearchSettings? = nil) {
        self.searches = searches
        self.custom = custom
        self.settings = settings
    }
}

/// Answer of `POST /email/find/bulk`: the batch runs in the background.
public struct EmailFindBulkResponse: Decodable {
    /// Batch id, for `EmailFinder.getBulk(_:)`.
    public let id: String
    public let message: String?
    /// Credits debited at launch. Searches without an email are refunded.
    public let creditsUsed: Double?
    /// Estimated processing time in minutes (not guaranteed).
    public let estimatedDuration: Int?

    enum CodingKeys: String, CodingKey {
        case id
        case message
        case creditsUsed = "credits_used"
        case estimatedDuration = "estimated_duration"
    }
}

/// Result of `GET /email/find/bulk`. While `general.status` is `ongoing`, `stats` only has
/// `finished` and `requested`, and there are no `results`.
public struct EmailFindBulkResult: Decodable {
    public let general: BulkGeneral
    public let stats: EmailFindBulkStats
    public let results: [EmailFindBulkItem]?
}

public struct EmailFindBulkStats: Decodable {
    /// Searches finished.
    public let finished: Int?
    /// Searches requested.
    public let requested: Int?
    /// Emails found.
    public let valid: Int?
    public let creditsCost: EmailFindBulkCreditsCost?

    enum CodingKeys: String, CodingKey {
        case finished
        case requested
        case valid
        case creditsCost = "credits_cost"
    }
}

public struct EmailFindBulkCreditsCost: Decodable {
    /// Credits charged at launch.
    public let initial: Double?
    /// Credits refunded for the searches without an email.
    public let refunded: Double?
    /// Final cost.
    public let final: Double?
}

public struct EmailFindBulkItem: Decodable {
    /// Position of the search in the `searches` sent (`"0"`, `"1"`…).
    public let index: String
    /// `valid` (email found) or `invalid` (not found).
    public let qualification: String
    /// The email found, when `valid`.
    public let email: String?
    /// Contact information, when `valid`.
    public let info: EmailFindBulkInfo?
    /// The search as it was sent.
    public let rawParams: [String: JSONValue]?
    /// The `custom` value sent with this search, returned as-is.
    public let custom: JSONValue?

    enum CodingKeys: String, CodingKey {
        case index
        case qualification
        case email
        case info
        case rawParams = "raw_params"
        case custom
    }
}

public struct EmailFindBulkInfo: Decodable {
    public let domain: String?
    public let firstname: String?
    public let lastname: String?
    /// `male` or `female`, when `retrieveGender` was set.
    public let gender: String?
    /// Additional company data, when available.
    public let companyInfo: [String: JSONValue]?
}

// MARK: - Email Verifier

public struct VerifySingleParams: Encodable {
    /// The email to verify.
    public var email: String
    /// Your own data, returned as-is in the result and the webhook.
    public var custom: JSONValue?
    public var settings: WebhookSettings?

    public init(email: String, custom: JSONValue? = nil, settings: WebhookSettings? = nil) {
        self.email = email
        self.custom = custom
        self.settings = settings
    }
}

/// Answer of `POST /email/verify/single`: the verification runs in the background.
public struct VerifySingleResponse: Decodable {
    /// Verification id, for `EmailVerifier.get(_:)`.
    public let id: String
    public let message: String?
    /// Credits debited (0.25).
    public let creditsUsed: Double?
    public let credits: CreditBreakdown?

    enum CodingKeys: String, CodingKey {
        case id
        case message
        case creditsUsed = "credits_used"
        case credits
    }
}

/// Result of `GET /email/verify/single`.
public struct VerifySingleResult: Decodable {
    /// `valid` (deliverable), `invalid` (not deliverable) or `ongoing` (still running).
    public let qualification: String
    /// The email verified. Absent while `ongoing`.
    public let email: String?
    /// The `custom` value sent with the verification, returned as-is.
    public let custom: JSONValue?
}

public struct VerifyBulkParams: Encodable {
    /// Up to 5,000 email addresses.
    public var verifications: [String]
    /// Your own data, returned as-is in `general.custom` of the result.
    public var custom: JSONValue?
    public var settings: WebhookSettings?

    public init(verifications: [String], custom: JSONValue? = nil, settings: WebhookSettings? = nil) {
        self.verifications = verifications
        self.custom = custom
        self.settings = settings
    }
}

/// Answer of `POST /email/verify/bulk`: the batch runs in the background.
public struct VerifyBulkResponse: Decodable {
    /// Batch id, for `EmailVerifier.getBulk(_:)`.
    public let id: String
    public let message: String?
    public let creditsUsed: Double?
    /// Estimated processing time in minutes (not guaranteed).
    public let estimatedDuration: Int?
    public let credits: CreditBreakdown?

    enum CodingKeys: String, CodingKey {
        case id
        case message
        case creditsUsed = "credits_used"
        case estimatedDuration = "estimated_duration"
        case credits
    }
}

/// Result of `GET /email/verify/bulk`. While `general.status` is `ongoing`, `stats` only has
/// `finished` and `requested`, and there are no `results`.
public struct VerifyBulkResult: Decodable {
    public let general: BulkGeneral
    public let stats: VerifyBulkStats
    public let results: [VerifyBulkItem]?
}

public struct VerifyBulkStats: Decodable {
    /// Verifications finished (while `ongoing`).
    public let finished: Int?
    /// Verifications requested.
    public let requested: Int?
    /// Valid emails.
    public let valid: Int?
    /// Credits consumed.
    public let creditsCost: Double?

    enum CodingKeys: String, CodingKey {
        case finished
        case requested
        case valid
        case creditsCost = "credits_cost"
    }
}

public struct VerifyBulkItem: Decodable {
    /// Identifier of this verification in the batch.
    public let index: String
    public let email: String
    /// `valid` (deliverable) or `invalid` (not deliverable).
    public let qualification: String
}

// MARK: - Phone Finder

/// One phone search: a LinkedIn profile URL (recommended, it prevails), or
/// `firstname` + `lastname` + a company (`companyDomain` or `companyName`).
public struct PhoneFindParams: Encodable {
    /// LinkedIn profile URL of the person.
    public var linkedinUrl: String?
    public var firstname: String?
    public var lastname: String?
    public var companyDomain: String?
    public var companyName: String?
    /// Your own data (an internal id, for example), returned as-is in the result.
    public var custom: JSONValue?
    /// Settings of a single search. In a bulk, set them on `PhoneFindBulkParams`.
    public var settings: WebhookSettings?

    public init(
        linkedinUrl: String? = nil,
        firstname: String? = nil,
        lastname: String? = nil,
        companyDomain: String? = nil,
        companyName: String? = nil,
        custom: JSONValue? = nil,
        settings: WebhookSettings? = nil
    ) {
        self.linkedinUrl = linkedinUrl
        self.firstname = firstname
        self.lastname = lastname
        self.companyDomain = companyDomain
        self.companyName = companyName
        self.custom = custom
        self.settings = settings
    }

    enum CodingKeys: String, CodingKey {
        case linkedinUrl = "linkedin_url"
        case firstname
        case lastname
        case companyDomain = "company_domain"
        case companyName = "company_name"
        case custom
        case settings
    }
}

/// Answer of `POST /phone/single`: the search runs in the background.
public struct PhoneFindResponse: Decodable {
    /// Search id, for `PhoneFinder.get(_:)`.
    public let id: String
    public let message: String?
    /// Credits debited, refunded if no number is found.
    public let creditsUsed: Double?
    public let credits: CreditBreakdown?

    enum CodingKeys: String, CodingKey {
        case id
        case message
        case creditsUsed = "credits_used"
        case credits
    }
}

/// Result of `GET /phone/single`.
public struct PhoneFindResult: Decodable {
    /// `found`, `not_found` or `ongoing` (still running).
    public let qualification: String
    /// The phone number, when `found`.
    public let number: String?
    /// ISO 3166-1 alpha-2 country code of the number.
    public let country: String?
    /// The search as it was sent.
    public let params: [String: JSONValue]?
    /// The `custom` value sent with the search, returned as-is.
    public let custom: JSONValue?
}

public struct PhoneFindBulkParams: Encodable {
    /// Up to 3,000 searches.
    public var searches: [PhoneFindParams]
    /// Your own data, returned as-is in `general.custom` of the result.
    public var custom: JSONValue?
    public var settings: WebhookSettings?

    public init(searches: [PhoneFindParams], custom: JSONValue? = nil, settings: WebhookSettings? = nil) {
        self.searches = searches
        self.custom = custom
        self.settings = settings
    }
}

/// Answer of `POST /phone/bulk`: the batch runs in the background.
public struct PhoneBulkResponse: Decodable {
    /// Batch id, for `PhoneFinder.getBulk(_:)`.
    public let id: String
    public let message: String?
    /// Credits debited, refunded for the numbers not found.
    public let creditsUsed: Double?
    /// Estimated processing time in minutes (not guaranteed).
    public let estimatedDuration: Int?
    public let credits: CreditBreakdown?

    enum CodingKeys: String, CodingKey {
        case id
        case message
        case creditsUsed = "credits_used"
        case estimatedDuration = "estimated_duration"
        case credits
    }
}

/// Result of `GET /phone/bulk`. While `general.status` is `ongoing`, `stats` only has
/// `finished` and `requested`, and there are no `results`.
public struct PhoneBulkResult: Decodable {
    public let general: BulkGeneral
    public let stats: PhoneBulkStats
    public let results: [PhoneBulkItem]?
}

public struct PhoneBulkStats: Decodable {
    /// Searches finished (while `ongoing`).
    public let finished: Int?
    /// Searches requested.
    public let requested: Int?
    /// Numbers found.
    public let found: Int?
    /// Credits consumed.
    public let creditsCost: Double?
    /// Credits refunded for the searches without a number.
    public let creditsToRefund: Double?

    enum CodingKeys: String, CodingKey {
        case finished
        case requested
        case found
        case creditsCost = "credits_cost"
        case creditsToRefund = "credits_to_refund"
    }
}

public struct PhoneBulkItem: Decodable {
    /// Position of the search in the `searches` sent.
    public let index: Int
    /// `found` or `not_found`.
    public let qualification: String
    /// The phone number, when `found`.
    public let number: String?
    /// ISO 3166-1 alpha-2 country code of the number.
    public let country: String?
    /// The search as it was sent.
    public let params: [String: JSONValue]?

    enum CodingKeys: String, CodingKey {
        case index
        case qualification
        case number
        case country
        case params
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        index = try container.decode(Int.self, forKey: .index)
        qualification = try container.decode(String.self, forKey: .qualification)
        // The API sends an empty string for a number not found.
        let number = try container.decodeIfPresent(String.self, forKey: .number)
        self.number = number?.isEmpty == true ? nil : number
        country = try container.decodeIfPresent(String.self, forKey: .country)
        params = try container.decodeIfPresent([String: JSONValue].self, forKey: .params)
    }
}

// MARK: - Account

public struct AccountInfo: Decodable {
    /// Current credit balance.
    public let credits: Double
    /// Registered webhook URLs. Absent when none is configured.
    public let webhooks: [String]?
}
