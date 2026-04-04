import Foundation

class HTTPClient {
    private let apiKey: String
    private let baseURL: String
    private let session: URLSession

    init(apiKey: String, baseURL: String) {
        self.apiKey = apiKey
        self.baseURL = baseURL
        self.session = URLSession.shared
    }

    func get<T: Decodable>(path: String) async throws -> T {
        var request = URLRequest(url: URL(string: baseURL + path)!)
        request.httpMethod = "GET"
        request.setValue(apiKey, forHTTPHeaderField: "x-api-key")
        return try await perform(request)
    }

    func post<B: Encodable, T: Decodable>(path: String, body: B) async throws -> T {
        var request = URLRequest(url: URL(string: baseURL + path)!)
        request.httpMethod = "POST"
        request.setValue(apiKey, forHTTPHeaderField: "x-api-key")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let encoder = JSONEncoder()
        encoder.keyEncodingStrategy = .convertToSnakeCase
        request.httpBody = try encoder.encode(body)

        return try await perform(request)
    }

    private func perform<T: Decodable>(_ request: URLRequest) async throws -> T {
        let (data, response) = try await session.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw EnrowError.api(status: 0, error: "UnknownError", message: "Invalid response")
        }

        if httpResponse.statusCode >= 400 {
            let errorBody = try? JSONDecoder().decode(APIError.self, from: data)
            let message = errorBody?.message ?? "Unknown error"
            let error = errorBody?.error ?? "UnknownError"

            switch httpResponse.statusCode {
            case 401: throw EnrowError.authentication(message: message)
            case 422: throw EnrowError.insufficientBalance(message: message)
            case 429: throw EnrowError.rateLimit(message: message)
            default: throw EnrowError.api(status: httpResponse.statusCode, error: error, message: message)
            }
        }

        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return try decoder.decode(T.self, from: data)
    }
}

private struct APIError: Decodable {
    let error: String?
    let message: String?
}
