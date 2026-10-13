import Enrow
import Foundation

// Foundation is only imported here: with the Command Line Tools (no Xcode), a file that
// imports both Testing and Foundation fails on the missing `_Testing_Foundation` overlay.

/// An `Enrow` client whose requests never leave the process: each one gets the canned
/// `status` and `body`, and is recorded. Each instance has its own host, so tests can run
/// in parallel.
final class StubbedAPI {
    let enrow: Enrow
    private let stub: StubURLProtocol.Stub

    init(status: Int = 200, body: String) {
        stub = StubURLProtocol.Stub(status: status, body: Data(body.utf8))
        let host = StubURLProtocol.register(stub)
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [StubURLProtocol.self]
        enrow = Enrow(
            apiKey: "test-api-key",
            baseURL: "https://\(host)",
            session: URLSession(configuration: configuration)
        )
    }

    private var request: URLRequest? { stub.requests.last?.request }

    /// HTTP method of the last request sent.
    var method: String? { request?.httpMethod }

    /// URL path of the last request sent.
    var path: String? { request?.url?.path }

    /// URL query of the last request sent.
    var query: String? { request?.url?.query }

    /// A header of the last request sent.
    func header(_ name: String) -> String? { request?.value(forHTTPHeaderField: name) }

    /// The JSON body of the last request sent.
    var body: [String: Any]? {
        guard let data = stub.requests.last?.body else { return nil }
        return (try? JSONSerialization.jsonObject(with: data)) as? [String: Any]
    }
}

/// The text Foundation gives an HTTP status (`"bad gateway"` for 502).
func statusText(_ status: Int) -> String {
    HTTPURLResponse.localizedString(forStatusCode: status)
}

final class StubURLProtocol: URLProtocol {
    final class Stub {
        let status: Int
        let body: Data
        private let lock = NSLock()
        private var recorded: [(request: URLRequest, body: Data?)] = []

        init(status: Int, body: Data) {
            self.status = status
            self.body = body
        }

        var requests: [(request: URLRequest, body: Data?)] {
            lock.lock()
            defer { lock.unlock() }
            return recorded
        }

        func record(_ request: URLRequest, body: Data?) {
            lock.lock()
            defer { lock.unlock() }
            recorded.append((request, body))
        }
    }

    private static let lock = NSLock()
    private static var stubs: [String: Stub] = [:]

    static func register(_ stub: Stub) -> String {
        let host = "\(UUID().uuidString.lowercased()).stub.test"
        lock.lock()
        defer { lock.unlock() }
        stubs[host] = stub
        return host
    }

    private static func stub(for host: String) -> Stub? {
        lock.lock()
        defer { lock.unlock() }
        return stubs[host]
    }

    override class func canInit(with request: URLRequest) -> Bool { true }

    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        guard let url = request.url, let host = url.host, let stub = Self.stub(for: host) else {
            client?.urlProtocol(self, didFailWithError: URLError(.unsupportedURL))
            return
        }
        stub.record(request, body: Self.body(of: request))
        let response = HTTPURLResponse(
            url: url,
            statusCode: stub.status,
            httpVersion: "HTTP/1.1",
            headerFields: ["Content-Type": "application/json"]
        )!
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: stub.body)
        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}

    /// URLSession hands the body to the protocol as a stream.
    private static func body(of request: URLRequest) -> Data? {
        if let body = request.httpBody { return body }
        guard let stream = request.httpBodyStream else { return nil }
        stream.open()
        defer { stream.close() }
        var data = Data()
        var buffer = [UInt8](repeating: 0, count: 4096)
        while stream.hasBytesAvailable {
            let read = stream.read(&buffer, maxLength: buffer.count)
            if read <= 0 { break }
            data.append(buffer, count: read)
        }
        return data
    }
}
