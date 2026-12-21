import Foundation
#if canImport(AdServices)
import AdServices
#endif
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

enum AppleAdsAttribution {
    static func fetch(session: URLSession) async throws -> [String: JSONValue]? {
        #if canImport(AdServices) && os(iOS)
        let token = try AAAttribution.attributionToken()
        var request = URLRequest(url: URL(string: "https://api-adservices.apple.com/api/v1/")!)
        request.httpMethod = "POST"
        request.setValue("text/plain", forHTTPHeaderField: "Content-Type")
        request.httpBody = Data(token.utf8)
        for attempt in 0..<3 {
            let (data, response) = try await session.data(for: request)
            let status = (response as? HTTPURLResponse)?.statusCode
            if status == 200 { return try JSONDecoder().decode([String: JSONValue].self, from: data) }
            guard status == 404 || status == 429 || (status ?? 0) >= 500 else { return nil }
            if attempt < 2 { try await Task.sleep(nanoseconds: 5_000_000_000) }
        }
        #endif
        return nil
    }
}
