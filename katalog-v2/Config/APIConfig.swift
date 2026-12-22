import Foundation

enum APIConfig {
    static let baseURL = "https://api.rawg.io/api"
    static let defaultPageSize = 20

    static let apiKey = "d16f7ed1175d476d9cd6bf728bea4eb2"

    static var isAPIKeyConfigured: Bool {
        let trimmed = apiKey.trimmingCharacters(in: .whitespacesAndNewlines)
        return !trimmed.isEmpty && trimmed != "YOUR_RAWG_API_KEY"
    }
}
