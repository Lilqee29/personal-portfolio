import AppIntents
import Foundation
import WidgetKit

struct WidgetTestRow: Codable {
    let id: Int
    let message: String
    let acknowledged: Bool

    enum CodingKeys: String, CodingKey {
        case id
        case message
        case acknowledged
    }
}

enum SupabaseWidgetSmokeTestClient {
    static func fetchLatestMessage() async throws -> WidgetTestRow? {
        var components = URLComponents(
            url: WidgetSupabaseConfig.projectURL.appendingPathComponent("rest/v1/widget_test"),
            resolvingAgainstBaseURL: false
        )!
        components.queryItems = [
            URLQueryItem(name: "select", value: "id,message,acknowledged"),
            URLQueryItem(name: "order", value: "created_at.desc"),
            URLQueryItem(name: "limit", value: "1")
        ]

        let rows: [WidgetTestRow] = try await request(components.url!, method: "GET")
        return rows.first
    }

    static func setAcknowledged(id: Int, acknowledged: Bool) async throws {
        var components = URLComponents(
            url: WidgetSupabaseConfig.projectURL.appendingPathComponent("rest/v1/widget_test"),
            resolvingAgainstBaseURL: false
        )!
        components.queryItems = [URLQueryItem(name: "id", value: "eq.\(id)")]

        let body = try JSONEncoder().encode(["acknowledged": acknowledged])
        let _: EmptyResponse = try await request(
            components.url!,
            method: "PATCH",
            body: body,
            extraHeaders: ["Prefer": "return=minimal"]
        )
    }

    private static func request<T: Decodable>(
        _ url: URL,
        method: String,
        body: Data? = nil,
        extraHeaders: [String: String] = [:]
    ) async throws -> T {
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.httpBody = body
        request.setValue(WidgetSupabaseConfig.anonKey, forHTTPHeaderField: "apikey")
        request.setValue("Bearer \(WidgetSupabaseConfig.anonKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        extraHeaders.forEach { request.setValue($0.value, forHTTPHeaderField: $0.key) }

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse,
              (200..<300).contains(httpResponse.statusCode) else {
            throw URLError(.badServerResponse)
        }

        if T.self == EmptyResponse.self {
            return EmptyResponse() as! T
        }

        return try JSONDecoder().decode(T.self, from: data)
    }
}

struct EmptyResponse: Decodable {}

/// Interactive-widget proof of concept for a "Yes" button.
/// Wire this intent to a Button in an iOS 17+ widget view.
struct AcknowledgeWidgetTestIntent: AppIntent {
    static var title: LocalizedStringResource = "Acknowledge Widget Test"

    @Parameter(title: "Row ID")
    var rowID: Int

    init() {}

    init(rowID: Int) {
        self.rowID = rowID
    }

    func perform() async throws -> some IntentResult {
        try await SupabaseWidgetSmokeTestClient.setAcknowledged(id: rowID, acknowledged: true)
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}
