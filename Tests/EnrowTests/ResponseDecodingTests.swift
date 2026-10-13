import Enrow
import Testing

// The bodies below are the response examples of https://docs.enrow.io/api-reference,
// served with their HTTP status through the public methods of the SDK.

@Suite("Email Finder responses")
struct EmailFinderResponseTests {
    @Test func findSingle() async throws {
        let api = StubbedAPI(body: """
        {
          "message": "Single search operating",
          "id": "0cf517bc-16e8-45bc-b967-ab9116b3c804",
          "credits_used": 1
        }
        """)
        let search = try await api.enrow.email.find(EmailFindParams(companyDomain: "dundermifflin.com", fullname: "Dwight Schrute"))
        #expect(search.id == "0cf517bc-16e8-45bc-b967-ab9116b3c804")
        #expect(search.message == "Single search operating")
        #expect(search.creditsUsed == 1)
    }

    @Test func getSingle() async throws {
        let api = StubbedAPI(body: """
        {
          "email": "dwight.schrute@dundermifflin.com",
          "custom": {
            "external_id": "do4eIF8jF40x!",
            "partition_number": 2
          },
          "info": {
            "company_domain": "dundermifflin.com",
            "fullname": "Dwight Schrute",
            "firstname": "dwight",
            "lastname": "schrute"
          },
          "qualification": "valid"
        }
        """)
        let result = try await api.enrow.email.get("0cf517bc-16e8-45bc-b967-ab9116b3c804")
        #expect(result.qualification == "valid")
        #expect(result.email == "dwight.schrute@dundermifflin.com")
        #expect(result.custom?["external_id"] == "do4eIF8jF40x!")
        #expect(result.custom?["partition_number"] == 2)
        let info = try #require(result.info)
        #expect(info.companyDomain == "dundermifflin.com")
        #expect(info.fullname == "Dwight Schrute")
        #expect(info.firstname == "dwight")
        #expect(info.lastname == "schrute")
        #expect(info.gender == nil)
        #expect(result.linkedinStatus == nil)
    }

    @Test func getSingleOngoing() async throws {
        let api = StubbedAPI(status: 202, body: #"{ "qualification": "ongoing" }"#)
        let result = try await api.enrow.email.get("0cf517bc-16e8-45bc-b967-ab9116b3c804")
        #expect(result.qualification == "ongoing")
        #expect(result.email == nil)
        #expect(result.info == nil)
    }

    @Test func getSingleFromLinkedinFound() async throws {
        let api = StubbedAPI(body: """
        {
          "email": "dwight.schrute@dundermifflin.com",
          "custom": {
            "crm_id": "lead_001"
          },
          "info": {
            "company_domain": "dundermifflin.com",
            "company_name": "Dunder Mifflin",
            "firstname": "Dwight",
            "lastname": "Schrute"
          },
          "linkedin_status": "found",
          "linkedin_url": "https://www.linkedin.com/in/dwight-schrute",
          "qualification": "valid",
          "credits_used": 1
        }
        """)
        let result = try await api.enrow.email.get("0cf517bc-16e8-45bc-b967-ab9116b3c804")
        #expect(result.qualification == "valid")
        #expect(result.linkedinStatus == "found")
        #expect(result.linkedinUrl == "https://www.linkedin.com/in/dwight-schrute")
        #expect(result.info?.companyName == "Dunder Mifflin")
        #expect(result.creditsUsed == 1)
        // `custom` keys are returned as sent, never converted.
        #expect(result.custom == ["crm_id": "lead_001"])
    }

    @Test func getSingleFromLinkedinWithoutEmail() async throws {
        let api = StubbedAPI(body: """
        {
          "custom": {
            "crm_id": "lead_001"
          },
          "linkedin_status": "no_current_company",
          "linkedin_url": "https://www.linkedin.com/in/dwight-schrute",
          "qualification": "invalid",
          "credits_used": 0.25
        }
        """)
        let result = try await api.enrow.email.get("0cf517bc-16e8-45bc-b967-ab9116b3c804")
        #expect(result.qualification == "invalid")
        #expect(result.linkedinStatus == "no_current_company")
        #expect(result.email == nil)
        #expect(result.info == nil)
        #expect(result.creditsUsed == 0.25)
    }

    @Test func findBulk() async throws {
        let api = StubbedAPI(status: 201, body: """
        {
          "message": "Bulk search operating",
          "id": "0cf517bc-16e8-45bc-b967-ab9116b3c804",
          "credits_used": 3,
          "estimated_duration": 1
        }
        """)
        let batch = try await api.enrow.email.findBulk(EmailFindBulkParams(searches: [
            EmailFindParams(companyDomain: "dundermifflin.com", fullname: "Dwight Schrute"),
        ]))
        #expect(batch.id == "0cf517bc-16e8-45bc-b967-ab9116b3c804")
        #expect(batch.creditsUsed == 3)
        #expect(batch.estimatedDuration == 1)
    }

    @Test func getBulkCompleted() async throws {
        let api = StubbedAPI(body: """
        {
          "general": {
            "id": "3d4cb64e-i64d-41e8-a686-736751004a32",
            "status": "completed",
            "custom": "campaign_q2"
          },
          "stats": {
            "finished": 3,
            "requested": 3,
            "valid": 2,
            "credits_cost": {
              "initial": 3,
              "refunded": 1,
              "final": 2
            }
          },
          "results": [
            {
              "index": "0",
              "qualification": "valid",
              "email": "dwight.schrute@dundermifflin.com",
              "info": {
                "domain": "dundermifflin.com",
                "firstname": "Dwight",
                "lastname": "Schrute",
                "companyInfo": {
                  "name": "Dunder Mifflin"
                }
              },
              "raw_params": {
                "company_domain": "dundermifflin.com",
                "fullname": "Dwight Schrute"
              },
              "custom": "lead_001"
            },
            {
              "index": "1",
              "qualification": "valid",
              "email": "jim.halpert@dundermifflin.com",
              "info": {
                "domain": "dundermifflin.com",
                "firstname": "Jim",
                "lastname": "Halpert",
                "companyInfo": {
                  "name": "Dunder Mifflin"
                }
              },
              "raw_params": {
                "company_domain": "dundermifflin.com",
                "fullname": "Jim Halpert"
              },
              "custom": "lead_002"
            },
            {
              "index": "2",
              "qualification": "invalid",
              "email": null,
              "raw_params": {
                "company_domain": "dundermifflin.com",
                "fullname": "Ryan Howard"
              },
              "custom": "lead_003"
            }
          ]
        }
        """)
        let bulk = try await api.enrow.email.getBulk("3d4cb64e-i64d-41e8-a686-736751004a32")
        #expect(bulk.general.status == "completed")
        #expect(bulk.general.custom == "campaign_q2")
        #expect(bulk.stats.valid == 2)
        #expect(bulk.stats.creditsCost?.initial == 3)
        #expect(bulk.stats.creditsCost?.refunded == 1)
        #expect(bulk.stats.creditsCost?.final == 2)
        let results = try #require(bulk.results)
        #expect(results.count == 3)
        #expect(results[0].index == "0")
        #expect(results[0].email == "dwight.schrute@dundermifflin.com")
        #expect(results[0].info?.firstname == "Dwight")
        #expect(results[0].info?.companyInfo?["name"] == "Dunder Mifflin")
        #expect(results[0].rawParams?["fullname"] == "Dwight Schrute")
        #expect(results[0].custom == "lead_001")
        #expect(results[2].qualification == "invalid")
        #expect(results[2].email == nil)
        #expect(results[2].info == nil)
    }

    @Test func getBulkOngoing() async throws {
        let api = StubbedAPI(body: """
        {
          "general": { "id": "3d4cb64e-i64d-41e8-a686-736751004a32", "status": "ongoing" },
          "stats": { "finished": 1, "requested": 3 }
        }
        """)
        let bulk = try await api.enrow.email.getBulk("3d4cb64e-i64d-41e8-a686-736751004a32")
        #expect(bulk.general.status == "ongoing")
        #expect(bulk.stats.finished == 1)
        #expect(bulk.stats.requested == 3)
        #expect(bulk.stats.creditsCost == nil)
        #expect(bulk.results == nil)
    }
}

@Suite("Email Verifier responses")
struct EmailVerifierResponseTests {
    @Test func verifySingle() async throws {
        let api = StubbedAPI(body: """
        {
          "message": "Single verification operating",
          "id": "0cf517bc-16e8-45bc-b967-ab9116b3c804",
          "credits_used": 0.25,
          "credits": {
            "amount": 0.25,
            "source": "sub",
            "split": { "fromPaygo": 0, "fromSub": 0.25 }
          }
        }
        """)
        let verification = try await api.enrow.verify.single(VerifySingleParams(email: "pam.beesly@dundermifflin.com"))
        #expect(verification.id == "0cf517bc-16e8-45bc-b967-ab9116b3c804")
        #expect(verification.creditsUsed == 0.25)
        #expect(verification.credits?.source == "sub")
        #expect(verification.credits?.split?.fromSub == 0.25)
        #expect(verification.credits?.split?.fromPaygo == 0)
    }

    @Test func getSingle() async throws {
        let api = StubbedAPI(body: """
        {
          "email": "pam.beesly@dundermifflin.com",
          "custom": {
            "external_id": "do4eIF8jF40x!"
          },
          "qualification": "valid"
        }
        """)
        let result = try await api.enrow.verify.get("0cf517bc-16e8-45bc-b967-ab9116b3c804")
        #expect(result.qualification == "valid")
        #expect(result.email == "pam.beesly@dundermifflin.com")
        #expect(result.custom?["external_id"]?.stringValue == "do4eIF8jF40x!")
    }

    @Test func getSingleOngoing() async throws {
        let api = StubbedAPI(status: 202, body: #"{ "qualification": "ongoing" }"#)
        let result = try await api.enrow.verify.get("0cf517bc-16e8-45bc-b967-ab9116b3c804")
        #expect(result.qualification == "ongoing")
        #expect(result.email == nil)
    }

    @Test func verifyBulk() async throws {
        let api = StubbedAPI(status: 201, body: """
        {
          "message": "Bulk verification operating",
          "id": "0cf517bc-16e8-45bc-b967-ab9116b3c804",
          "credits_used": 0.75,
          "estimated_duration": 1
        }
        """)
        let batch = try await api.enrow.verify.bulk(VerifyBulkParams(verifications: [
            "pam.beesly@dundermifflin.com",
            "angela.martin@dundermifflin.com",
            "stanley.hudson@dundermifflin.com",
        ]))
        #expect(batch.id == "0cf517bc-16e8-45bc-b967-ab9116b3c804")
        #expect(batch.creditsUsed == 0.75)
        #expect(batch.estimatedDuration == 1)
        #expect(batch.credits == nil)
    }

    @Test func getBulkCompleted() async throws {
        let api = StubbedAPI(body: """
        {
          "general": {
            "id": "9d4fa0ed-f76b-409f-bee4-d5468ebda70e",
            "status": "completed"
          },
          "results": [
            {
              "email": "pam.beesly@dundermifflin.com",
              "index": "195f87c6-376e-4eca-9861-f92935413b0c",
              "qualification": "valid"
            },
            {
              "email": "angela.martin@dundermifflin.com",
              "index": "662784ae-3722-47af-b056-7554e013f73b",
              "qualification": "valid"
            }
          ],
          "stats": {
            "credits_cost": 0.5,
            "requested": 2,
            "valid": 2
          }
        }
        """)
        let bulk = try await api.enrow.verify.getBulk("9d4fa0ed-f76b-409f-bee4-d5468ebda70e")
        #expect(bulk.general.status == "completed")
        #expect(bulk.stats.creditsCost == 0.5)
        #expect(bulk.stats.valid == 2)
        let results = try #require(bulk.results)
        #expect(results.map(\.email) == ["pam.beesly@dundermifflin.com", "angela.martin@dundermifflin.com"])
        #expect(results[0].index == "195f87c6-376e-4eca-9861-f92935413b0c")
        #expect(results[1].qualification == "valid")
    }

    @Test func getBulkOngoing() async throws {
        let api = StubbedAPI(body: """
        {
          "general": { "id": "9d4fa0ed-f76b-409f-bee4-d5468ebda70e", "status": "ongoing" },
          "stats": { "finished": 0, "requested": 2 }
        }
        """)
        let bulk = try await api.enrow.verify.getBulk("9d4fa0ed-f76b-409f-bee4-d5468ebda70e")
        #expect(bulk.general.status == "ongoing")
        #expect(bulk.stats.finished == 0)
        #expect(bulk.results == nil)
    }
}

@Suite("Phone Finder responses")
struct PhoneFinderResponseTests {
    @Test func findSingle() async throws {
        let api = StubbedAPI(status: 201, body: """
        {
          "credits_used": 40,
          "id": "94cbc13b-7d77-4f41-83f0-60106daa7182",
          "message": "Single search operating",
          "credits": {
            "amount": 40,
            "source": "sub",
            "split": { "fromPaygo": 0, "fromSub": 40 }
          }
        }
        """)
        let search = try await api.enrow.phone.find(PhoneFindParams(linkedinUrl: "https://www.linkedin.com/in/michael-scott/"))
        #expect(search.id == "94cbc13b-7d77-4f41-83f0-60106daa7182")
        #expect(search.creditsUsed == 40)
        #expect(search.credits?.amount == 40)
    }

    @Test func getSingleFound() async throws {
        let api = StubbedAPI(body: """
        {
          "params": {
            "linkedin_url": "https://www.linkedin.com/in/michael-scott/"
          },
          "custom": "#u84hde941Jdx",
          "number": "+15705551234",
          "country": "US",
          "qualification": "found"
        }
        """)
        let result = try await api.enrow.phone.get("94cbc13b-7d77-4f41-83f0-60106daa7182")
        #expect(result.qualification == "found")
        #expect(result.number == "+15705551234")
        #expect(result.country == "US")
        #expect(result.custom == "#u84hde941Jdx")
        #expect(result.params?["linkedin_url"] == "https://www.linkedin.com/in/michael-scott/")
    }

    @Test func getSingleNotFound() async throws {
        let api = StubbedAPI(body: """
        {
          "params": {
            "linkedin_url": "https://www.linkedin.com/in/michael-scott/"
          },
          "qualification": "not_found"
        }
        """)
        let result = try await api.enrow.phone.get("94cbc13b-7d77-4f41-83f0-60106daa7182")
        #expect(result.qualification == "not_found")
        #expect(result.number == nil)
        #expect(result.country == nil)
    }

    @Test func getSingleOngoing() async throws {
        let api = StubbedAPI(status: 202, body: #"{ "qualification": "ongoing" }"#)
        let result = try await api.enrow.phone.get("94cbc13b-7d77-4f41-83f0-60106daa7182")
        #expect(result.qualification == "ongoing")
    }

    @Test func findBulk() async throws {
        let api = StubbedAPI(status: 201, body: """
        {
          "credits_used": 80,
          "estimated_duration": 1,
          "id": "e3b61122-d6a6-4ea7-b331-9b734682a76a",
          "message": "Bulk search operating",
          "credits": {
            "amount": 80,
            "source": "sub",
            "split": {
              "fromPaygo": 0,
              "fromSub": 80
            }
          }
        }
        """)
        let batch = try await api.enrow.phone.findBulk(PhoneFindBulkParams(searches: [
            PhoneFindParams(linkedinUrl: "https://www.linkedin.com/in/michael-scott"),
            PhoneFindParams(linkedinUrl: "https://www.linkedin.com/in/dwight-schrute"),
        ]))
        #expect(batch.id == "e3b61122-d6a6-4ea7-b331-9b734682a76a")
        #expect(batch.creditsUsed == 80)
        #expect(batch.estimatedDuration == 1)
        #expect(batch.credits?.split?.fromSub == 80)
    }

    @Test func getBulkCompleted() async throws {
        let api = StubbedAPI(body: """
        {
          "general": {
            "id": "e3b61122-d6a6-4ea7-b331-9b734682a76a",
            "status": "completed"
          },
          "results": [
            {
              "country": "US",
              "index": 0,
              "number": "+15705551234",
              "params": {
                "linkedin_url": "https://www.linkedin.com/in/michael-scott"
              },
              "qualification": "found"
            },
            {
              "country": "US",
              "index": 1,
              "number": "+15705555678",
              "params": {
                "linkedin_url": "https://www.linkedin.com/in/dwight-schrute"
              },
              "qualification": "found"
            }
          ],
          "stats": {
            "credits_cost": 80,
            "credits_to_refund": 0,
            "found": 2,
            "requested": 2
          }
        }
        """)
        let bulk = try await api.enrow.phone.getBulk("e3b61122-d6a6-4ea7-b331-9b734682a76a")
        #expect(bulk.general.status == "completed")
        #expect(bulk.stats.found == 2)
        #expect(bulk.stats.creditsCost == 80)
        #expect(bulk.stats.creditsToRefund == 0)
        let results = try #require(bulk.results)
        #expect(results.map(\.index) == [0, 1])
        #expect(results[1].number == "+15705555678")
        #expect(results[1].params?["linkedin_url"] == "https://www.linkedin.com/in/dwight-schrute")
    }

    @Test func getBulkNumberNotFound() async throws {
        // A number not found comes as `"number": ""` and no country.
        let api = StubbedAPI(body: """
        {
          "general": { "id": "e3b61122-d6a6-4ea7-b331-9b734682a76a", "status": "completed" },
          "results": [
            {
              "index": 0,
              "number": "",
              "params": { "firstname": "Michael", "lastname": "Scott", "company_domain": "dundermifflin.com" },
              "qualification": "not_found"
            }
          ],
          "stats": { "credits_cost": 40, "credits_to_refund": 40, "found": 0, "requested": 1 }
        }
        """)
        let bulk = try await api.enrow.phone.getBulk("e3b61122-d6a6-4ea7-b331-9b734682a76a")
        let item = try #require(bulk.results?.first)
        #expect(item.qualification == "not_found")
        #expect(item.number == nil)
        #expect(item.country == nil)
        #expect(item.params?["firstname"] == "Michael")
    }

    @Test func getBulkOngoing() async throws {
        let api = StubbedAPI(body: """
        {
          "general": { "id": "e3b61122-d6a6-4ea7-b331-9b734682a76a", "status": "ongoing" },
          "stats": { "finished": 1, "requested": 2 }
        }
        """)
        let bulk = try await api.enrow.phone.getBulk("e3b61122-d6a6-4ea7-b331-9b734682a76a")
        #expect(bulk.general.status == "ongoing")
        #expect(bulk.stats.requested == 2)
        #expect(bulk.results == nil)
    }
}

@Suite("Account responses")
struct AccountResponseTests {
    @Test func info() async throws {
        let api = StubbedAPI(body: """
        {
          "credits": 36000,
          "webhooks": [
            "https://api.mysuperwebsite/api/webhook"
          ]
        }
        """)
        let info = try await api.enrow.account.info()
        #expect(info.credits == 36000)
        #expect(info.webhooks == ["https://api.mysuperwebsite/api/webhook"])
    }

    @Test func infoWithoutWebhooks() async throws {
        let api = StubbedAPI(body: #"{ "credits": 8500.25 }"#)
        let info = try await api.enrow.account.info()
        #expect(info.credits == 8500.25)
        #expect(info.webhooks == nil)
    }
}
