import Foundation

struct AssistantMessage: Identifiable {
    let id = UUID()
    let role: String
    let text: String
}

/// Calls a developer-owned HTTPS proxy. Never embed a provider secret in an iOS binary.
actor AIService {
    let endpoint: URL?
    init(endpoint: URL? = URL(string: ProcessInfo.processInfo.environment["JUNO_AI_ENDPOINT"] ?? "")) {
        self.endpoint = endpoint
    }
    func reply(to prompt: String) async throws -> String {
        guard let endpoint, endpoint.scheme == "https" else {
            return "AI service is not configured. Add your HTTPS backend endpoint in the build configuration. Coordinate conversion and local GPS guidance remain available without AI."
        }
        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 30
        request.httpBody = try JSONSerialization.data(withJSONObject: ["message": prompt, "product": "Juno GPS"])
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }
        let object = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        guard let answer = object?["reply"] as? String else { throw URLError(.cannotParseResponse) }
        return answer
    }
}
