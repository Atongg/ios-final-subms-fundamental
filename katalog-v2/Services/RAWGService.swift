import Foundation

enum NetworkError: LocalizedError {
    case missingAPIKey
    case invalidURL
    case invalidResponse(statusCode: Int)
    case noData
    case decodingFailed(Error)
    case transport(Error)

    var errorDescription: String? {
        switch self {
        case .missingAPIKey:
            return "API Key RAWG belum diisi. Silakan masukkan API Key di APIConfig.swift."
        case .invalidURL:
            return "URL permintaan tidak valid."
        case .invalidResponse(let statusCode):
            if statusCode == 401 || statusCode == 403 {
                return "API Key RAWG tidak valid atau ditolak (HTTP \(statusCode))."
            }
            return "Server mengembalikan respons error (HTTP \(statusCode))."
        case .noData:
            return "Tidak ada data yang diterima dari server."
        case .decodingFailed:
            return "Gagal memproses data dari server."
        case .transport(let error):
            return "Koneksi bermasalah: \(error.localizedDescription)"
        }
    }
}

final class RAWGService {
    static let shared = RAWGService()

    private let session: URLSession
    private let decoder: JSONDecoder

    init(session: URLSession = .shared) {
        self.session = session
        self.decoder = JSONDecoder()
    }

    func fetchGames(
        pageSize: Int = APIConfig.defaultPageSize,
        searchQuery: String? = nil,
        completion: @escaping (Result<[Game], NetworkError>) -> Void
    ) {
        var queryItems = [
            URLQueryItem(name: "page_size", value: String(pageSize))
        ]
        if let query = searchQuery?.trimmingCharacters(in: .whitespacesAndNewlines), !query.isEmpty {
            queryItems.append(URLQueryItem(name: "search", value: query))
        }

        request(path: "/games", queryItems: queryItems) { (result: Result<GameListResponse, NetworkError>) in
            completion(result.map { $0.results })
        }
    }

    func fetchGameDetail(
        id: Int,
        completion: @escaping (Result<GameDetail, NetworkError>) -> Void
    ) {
        request(path: "/games/\(id)", queryItems: [], completion: completion)
    }

    private func request<T: Decodable>(
        path: String,
        queryItems: [URLQueryItem],
        completion: @escaping (Result<T, NetworkError>) -> Void
    ) {
        guard APIConfig.isAPIKeyConfigured else {
            DispatchQueue.main.async {
                completion(.failure(.missingAPIKey))
            }
            return
        }

        guard var components = URLComponents(string: APIConfig.baseURL + path) else {
            DispatchQueue.main.async {
                completion(.failure(.invalidURL))
            }
            return
        }

        var allItems = queryItems
        allItems.append(URLQueryItem(name: "key", value: APIConfig.apiKey))
        components.queryItems = allItems

        guard let url = components.url else {
            DispatchQueue.main.async {
                completion(.failure(.invalidURL))
            }
            return
        }

        let task = session.dataTask(with: url) { [weak self] data, response, error in
            guard let self else { return }

            if let error {
                DispatchQueue.main.async {
                    completion(.failure(.transport(error)))
                }
                return
            }

            if let httpResponse = response as? HTTPURLResponse,
               !(200...299).contains(httpResponse.statusCode) {
                DispatchQueue.main.async {
                    completion(.failure(.invalidResponse(statusCode: httpResponse.statusCode)))
                }
                return
            }

            guard let data else {
                DispatchQueue.main.async {
                    completion(.failure(.noData))
                }
                return
            }

            do {
                let decoded = try self.decoder.decode(T.self, from: data)
                DispatchQueue.main.async {
                    completion(.success(decoded))
                }
            } catch {
                DispatchQueue.main.async {
                    completion(.failure(.decodingFailed(error)))
                }
            }
        }
        task.resume()
    }
}
