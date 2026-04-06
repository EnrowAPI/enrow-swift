# Enrow Swift SDK

[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](https://opensource.org/licenses/MIT)
[![GitHub stars](https://img.shields.io/github/stars/EnrowAPI/enrow-swift)](https://github.com/EnrowAPI/enrow-swift)
[![Last commit](https://img.shields.io/github/last-commit/EnrowAPI/enrow-swift)](https://github.com/EnrowAPI/enrow-swift/commits)

Find and verify professional emails, phone numbers, and contact information with the [Enrow API](https://enrow.io).

## Install

### Swift Package Manager

Add to your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/EnrowAPI/enrow-swift", from: "1.0.0"),
]
```

Or in Xcode: File → Add Package Dependencies → enter the repo URL.

## Quick start

```swift
import Enrow

let enrow = Enrow(apiKey: "your_api_key")

let result = try await enrow.email.find(EmailFindParams(
    companyDomain: "apple.com",
    fullname: "Tim Cook"
))

print(result.email) // tcook@apple.com
```

## Email Finder

```swift
let search = try await enrow.email.find(EmailFindParams(
    companyDomain: "apple.com",
    fullname: "Tim Cook",
    settings: SearchSettings(countryCode: "US")
))

let result = try await enrow.email.get("search_abc123")

// Bulk
let batch = try await enrow.email.findBulk(EmailFindBulkParams(
    searches: [
        EmailFindParams(companyDomain: "apple.com", fullname: "Tim Cook"),
        EmailFindParams(companyDomain: "microsoft.com", fullname: "Satya Nadella"),
    ]
))
let results = try await enrow.email.getBulk(batch.batchId)
```

## Email Verifier

```swift
let verification = try await enrow.verify.single(VerifySingleParams(email: "tcook@apple.com"))
print(verification.qualification) // "valid"

let batch = try await enrow.verify.bulk(VerifyBulkParams(emails: ["a@b.com", "c@d.com"]))
let results = try await enrow.verify.getBulk(batch.batchId)
```

## Phone Finder

```swift
let phone = try await enrow.phone.find(PhoneFindParams(
    linkedinUrl: "https://linkedin.com/in/timcook"
))
let result = try await enrow.phone.get("phone_abc123")
```

## Reverse Email

```swift
let person = try await enrow.reverseEmail.find(ReverseEmailParams(email: "tcook@apple.com"))
print(person.firstName) // "Tim"
```

## Account

```swift
let info = try await enrow.account.info()
print(info.credits) // 8500
```

## Error handling

```swift
do {
    let result = try await enrow.email.find(params)
} catch EnrowError.rateLimit(let message) {
    print("Rate limited: \(message)")
} catch EnrowError.insufficientBalance(let message) {
    print("No credits: \(message)")
} catch EnrowError.authentication(let message) {
    print("Auth failed: \(message)")
} catch {
    print(error)
}
```

## Credits

| Endpoint | Cost |
|----------|------|
| Email Finder | 1 credit/email |
| Email Verifier | 0.25 credit/email |
| Phone Finder | 50 credits/phone |
| Reverse Email | 5 credits/lookup |

## Links

- [API Documentation](https://docs.enrow.io)
- [Enrow](https://enrow.io)

## License

MIT
