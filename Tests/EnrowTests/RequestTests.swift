import Enrow
import Testing

@Suite("Requests")
struct RequestTests {
    private let searchLaunched = #"{ "message": "Single search operating", "id": "abc", "credits_used": 1 }"#
    private let bulkLaunched = #"{ "message": "Bulk search operating", "id": "abc", "credits_used": 1, "estimated_duration": 1 }"#

    @Test func emailFindSendsTheDocumentedFields() async throws {
        let api = StubbedAPI(body: searchLaunched)
        _ = try await api.enrow.email.find(EmailFindParams(
            companyDomain: "dundermifflin.com",
            fullname: "Dwight Schrute",
            custom: ["crm_id": "lead_001", "crmRank": 2],
            settings: SearchSettings(countryCode: "FR", retrieveGender: true, retrieveCompanyInfo: true, webhook: "https://example.com/hook")
        ))

        #expect(api.method == "POST")
        #expect(api.path == "/email/find/single")
        #expect(api.header("x-api-key") == "test-api-key")
        #expect(api.header("Content-Type") == "application/json")

        let body = try #require(api.body)
        #expect(Set(body.keys) == ["company_domain", "fullname", "custom", "settings"])
        #expect(body["company_domain"] as? String == "dundermifflin.com")
        #expect(body["fullname"] as? String == "Dwight Schrute")
        // `custom` is an object, its keys sent as given.
        let custom = try #require(body["custom"] as? [String: Any])
        #expect(custom["crm_id"] as? String == "lead_001")
        #expect(custom["crmRank"] as? Int == 2)
        let settings = try #require(body["settings"] as? [String: Any])
        #expect(settings["country_code"] as? String == "FR")
        #expect(settings["retrieve_gender"] as? Bool == true)
        #expect(settings["retrieve_company_info"] as? Bool == true)
        #expect(settings["webhook"] as? String == "https://example.com/hook")
    }

    @Test func emailFindFromLinkedinUrl() async throws {
        let api = StubbedAPI(body: searchLaunched)
        _ = try await api.enrow.email.find(EmailFindParams(linkedinUrl: "https://www.linkedin.com/in/dwight-schrute"))
        let body = try #require(api.body)
        #expect(Set(body.keys) == ["linkedin_url"])
        #expect(body["linkedin_url"] as? String == "https://www.linkedin.com/in/dwight-schrute")
    }

    @Test func emailFindBulk() async throws {
        let api = StubbedAPI(status: 201, body: bulkLaunched)
        _ = try await api.enrow.email.findBulk(EmailFindBulkParams(
            searches: [
                EmailFindParams(companyDomain: "dundermifflin.com", fullname: "Dwight Schrute", custom: "lead_001"),
                EmailFindParams(companyName: "Dunder Mifflin", fullname: "Jim Halpert"),
            ],
            custom: ["campaign": "q2"],
            settings: SearchSettings(webhook: "https://example.com/hook")
        ))
        #expect(api.path == "/email/find/bulk")
        let body = try #require(api.body)
        let searches = try #require(body["searches"] as? [[String: Any]])
        #expect(searches.count == 2)
        #expect(searches[0]["custom"] as? String == "lead_001")
        #expect(searches[1]["company_name"] as? String == "Dunder Mifflin")
        #expect((body["custom"] as? [String: Any])?["campaign"] as? String == "q2")
        #expect((body["settings"] as? [String: Any])?["webhook"] as? String == "https://example.com/hook")
    }

    @Test func bulkVerificationSendsVerifications() async throws {
        let api = StubbedAPI(status: 201, body: bulkLaunched)
        _ = try await api.enrow.verify.bulk(VerifyBulkParams(verifications: ["pam.beesly@dundermifflin.com", "angela.martin@dundermifflin.com"]))
        #expect(api.path == "/email/verify/bulk")
        let body = try #require(api.body)
        #expect(Set(body.keys) == ["verifications"])
        #expect(body["verifications"] as? [String] == ["pam.beesly@dundermifflin.com", "angela.martin@dundermifflin.com"])
    }

    @Test func singleVerification() async throws {
        let api = StubbedAPI(body: #"{ "message": "Single verification operating", "id": "abc", "credits_used": 0.25 }"#)
        _ = try await api.enrow.verify.single(VerifySingleParams(email: "pam.beesly@dundermifflin.com", custom: ["external_id": "x1"]))
        #expect(api.path == "/email/verify/single")
        let body = try #require(api.body)
        #expect(body["email"] as? String == "pam.beesly@dundermifflin.com")
        #expect((body["custom"] as? [String: Any])?["external_id"] as? String == "x1")
    }

    @Test func phoneSearchByNameSendsFirstnameAndLastname() async throws {
        let api = StubbedAPI(status: 201, body: searchLaunched)
        _ = try await api.enrow.phone.find(PhoneFindParams(
            firstname: "Michael",
            lastname: "Scott",
            companyDomain: "dundermifflin.com",
            settings: WebhookSettings(webhook: "https://example.com/hook")
        ))
        #expect(api.path == "/phone/single")
        let body = try #require(api.body)
        #expect(Set(body.keys) == ["firstname", "lastname", "company_domain", "settings"])
        #expect(body["firstname"] as? String == "Michael")
        #expect(body["lastname"] as? String == "Scott")
    }

    @Test func phoneBulk() async throws {
        let api = StubbedAPI(status: 201, body: bulkLaunched)
        _ = try await api.enrow.phone.findBulk(PhoneFindBulkParams(searches: [
            PhoneFindParams(linkedinUrl: "https://www.linkedin.com/in/michael-scott"),
            PhoneFindParams(firstname: "Dwight", lastname: "Schrute", companyName: "Dunder Mifflin"),
        ]))
        #expect(api.path == "/phone/bulk")
        let searches = try #require(api.body?["searches"] as? [[String: Any]])
        #expect(searches[0]["linkedin_url"] as? String == "https://www.linkedin.com/in/michael-scott")
        #expect(Set(searches[1].keys) == ["firstname", "lastname", "company_name"])
    }

    @Test(arguments: [
        ("/email/find/single", "email.get"),
        ("/email/find/bulk", "email.getBulk"),
        ("/email/verify/single", "verify.get"),
        ("/email/verify/bulk", "verify.getBulk"),
        ("/phone/single", "phone.get"),
        ("/phone/bulk", "phone.getBulk"),
    ])
    func resultsAreReadWithTheIdInTheQuery(path: String, method: String) async throws {
        let api = StubbedAPI(status: 202, body: #"{ "qualification": "ongoing", "general": { "id": "x", "status": "ongoing" }, "stats": {} }"#)
        let id = "0cf517bc-16e8-45bc-b967-ab9116b3c804"
        switch method {
        case "email.get": _ = try await api.enrow.email.get(id)
        case "email.getBulk": _ = try await api.enrow.email.getBulk(id)
        case "verify.get": _ = try await api.enrow.verify.get(id)
        case "verify.getBulk": _ = try await api.enrow.verify.getBulk(id)
        case "phone.get": _ = try await api.enrow.phone.get(id)
        default: _ = try await api.enrow.phone.getBulk(id)
        }
        #expect(api.method == "GET")
        #expect(api.path == path)
        #expect(api.query == "id=\(id)")
        #expect(api.header("x-api-key") == "test-api-key")
    }

    @Test func accountInfo() async throws {
        let api = StubbedAPI(body: #"{ "credits": 1 }"#)
        _ = try await api.enrow.account.info()
        #expect(api.method == "GET")
        #expect(api.path == "/account/info")
        #expect(api.query == nil)
    }
}

@Suite("Errors")
struct ErrorTests {
    @Test func insufficientCreditsOnASingleEndpoint() async throws {
        let api = StubbedAPI(status: 402, body: #"{ "reason": "Insufficient credits", "success": false }"#)
        await #expect(throws: EnrowError.insufficientBalance(message: "Insufficient credits")) {
            try await api.enrow.email.find(EmailFindParams(companyDomain: "dundermifflin.com", fullname: "Dwight Schrute"))
        }
    }

    @Test func insufficientCreditsOnABulkEndpoint() async throws {
        let api = StubbedAPI(status: 402, body: #"{ "message": "Insufficient credits" }"#)
        await #expect(throws: EnrowError.insufficientBalance(message: "Insufficient credits")) {
            try await api.enrow.verify.bulk(VerifyBulkParams(verifications: ["pam.beesly@dundermifflin.com"]))
        }
    }

    @Test func authentication() async throws {
        let api = StubbedAPI(status: 401, body: #"{ "message": "This apikey is not valid" }"#)
        await #expect(throws: EnrowError.authentication(message: "This apikey is not valid")) {
            try await api.enrow.account.info()
        }
    }

    @Test func rateLimit() async throws {
        let api = StubbedAPI(status: 429, body: #"{ "message": "Too Many Requests" }"#)
        await #expect(throws: EnrowError.rateLimit(message: "Too Many Requests")) {
            try await api.enrow.phone.find(PhoneFindParams(linkedinUrl: "https://www.linkedin.com/in/michael-scott"))
        }
    }

    @Test func badRequest() async throws {
        let api = StubbedAPI(status: 400, body: #"{ "message": "missing fullname" }"#)
        await #expect(throws: EnrowError.api(status: 400, message: "missing fullname")) {
            try await api.enrow.email.find(EmailFindParams(companyDomain: "dundermifflin.com"))
        }
    }

    @Test func unknownSingleIdIsA500() async throws {
        let api = StubbedAPI(status: 500, body: #"{ "message": "Could not retrieve single search results" }"#)
        await #expect(throws: EnrowError.api(status: 500, message: "Could not retrieve single search results")) {
            try await api.enrow.email.get("unknown")
        }
    }

    @Test func bodyWithoutMessage() async throws {
        let api = StubbedAPI(status: 502, body: "Bad Gateway")
        await #expect(throws: EnrowError.api(status: 502, message: statusText(502))) {
            try await api.enrow.account.info()
        }
    }
}
