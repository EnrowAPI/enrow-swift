import Foundation

final class HTTPClient {
    private let apiKey: String
    private let baseURL: String
    private let session: URLSession

    init(apiKey: String, baseURL: String, session: URLSession) {
        self.apiKey = apiKey
        self.baseURL = baseURL.hasSuffix("/") ? String(baseURL.dropLast()) : baseURL
        self.session = session
    }

    /// GET `path`, with `?id=` when an id is given.
    func get<T: Decodable>(_ path: String, id: String? = nil) async throws -> T {
        var request = try makeRequest(path, id: id)
        request.httpMethod = "GET"
        return try await send(request)
    }

    func post<B: Encodable, T: Decodable>(_ path: String, body: B) async throws -> T {
        var request = try makeRequest(path, id: nil)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        // No key conversion: every type spells its JSON keys (`custom` keys stay as given).
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.withoutEscapingSlashes]
        request.httpBody = try encoder.encode(body)
        return try await send(request)
    }

    private func makeRequest(_ path: String, id: String?) throws -> URLRequest {
        guard var components = URLComponents(string: baseURL + path) else {
            throw URLError(.badURL)
        }
        if let id {
            components.queryItems = [URLQueryItem(name: "id", value: id)]
        }
        guard let url = components.url else {
            throw URLError(.badURL)
        }
        var request = URLRequest(url: url)
        request.setValue(apiKey, forHTTPHeaderField: "x-api-key")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        return request
    }

    private func send<T: Decodable>(_ request: URLRequest) async throws -> T {
        let (data, response) = try await session.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw EnrowError.api(status: 0, message: "Invalid response")
        }

        // 200, 201 and 202 (`qualification: "ongoing"`) all carry a body to decode.
        guard (200..<300).contains(httpResponse.statusCode) else {
            throw Self.error(status: httpResponse.statusCode, body: data)
        }

        return try JSONDecoder().decode(T.self, from: data)
    }

    /// Errors carry `{ "message": "..." }`, except an insufficient-credit 402 on a single
    /// endpoint, which carries `{ "reason": "...", "success": false }`.
    static func error(status: Int, body: Data) -> EnrowError {
        let errorBody = try? JSONDecoder().decode(APIErrorBody.self, from: body)
        let message = errorBody?.message ?? errorBody?.reason
            ?? HTTPURLResponse.localizedString(forStatusCode: status)

        switch status {
        case 401: return .authentication(message: message)
        case 402: return .insufficientBalance(message: message)
        case 429: return .rateLimit(message: message)
        default: return .api(status: status, message: message)
        }
    }
}

private struct APIErrorBody: Decodable {
    let message: String?
    let reason: String?
}
