import Foundation

enum WhatsAppServiceError: Error, LocalizedError {
    case invalidURL
    case invalidResponse
    case networkError(Error)
    case decodingError(Error)
    case noToken
    case serverError(String)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid server URL"
        case .invalidResponse:
            return "Invalid server response"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .decodingError(let error):
            return "Failed to decode response: \(error.localizedDescription)"
        case .noToken:
            return "No API token configured"
        case .serverError(let message):
            return "Server error: \(message)"
        }
    }
}

class WhatsAppService {

    static let shared = WhatsAppService()

    private let baseURL: URL
    private let keychainService = KeychainService.shared
    private let session: URLSession

    private init() {
        let defaultURLString = "https://vsquarenas.taild7039f.ts.net"

        guard let url = URL(string: defaultURLString) else {
            baseURL = URL(string: "https://example.com")!
            session = URLSession.shared
            return
        }

        baseURL = url
        session = URLSession(configuration: .default)
    }

    init(baseURL: URL) {
        self.baseURL = baseURL
        session = URLSession(configuration: .default)
    }

    // MARK: - Public API (Completion Handler based for iOS 12 compatibility)

    func health(completion: @escaping (Result<HealthResponse, WhatsAppServiceError>) -> Void) {
        let url = buildURL(path: "/health")
        performRequest(url: url, responseType: HealthResponse.self, completion: completion)
    }

    func status(completion: @escaping (Result<StatusResponse, WhatsAppServiceError>) -> Void) {
        let url = buildURL(path: "/api/v1/status")
        performRequest(url: url, responseType: StatusResponse.self, completion: completion)
    }

    func fetchChats(completion: @escaping (Result<[Chat], WhatsAppServiceError>) -> Void) {
        let url = buildURL(path: "/api/v1/chats")
        performRequest(url: url, responseType: ChatsResponse.self) { result in
            switch result {
            case .success(let response):
                completion(.success(response.chats))
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }

    // The bridge contract returns messages oldest-first and timestamps as Unix seconds.
    func fetchMessages(for chatID: String, limit: Int = 50, completion: @escaping (Result<[Message], WhatsAppServiceError>) -> Void) {
        var components = URLComponents(
            url: baseURL.appendingPathComponent("api/v1/chats").appendingPathComponent(chatID).appendingPathComponent("messages"),
            resolvingAgainstBaseURL: false
        )
        components?.queryItems = [URLQueryItem(name: "limit", value: String(max(1, min(limit, 100))))]

        guard let url = components?.url else {
            completion(.failure(.invalidURL))
            return
        }

        performRequest(url: url, responseType: MessagesResponse.self) { result in
            switch result {
            case .success(let response):
                completion(.success(response.messages))
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }

    func refreshMessages(for chatID: String, completion: @escaping (Result<[Message], WhatsAppServiceError>) -> Void) {
        let url = baseURL.appendingPathComponent("api/v1/chats").appendingPathComponent(chatID).appendingPathComponent("refresh")
        performRequest(url: url, responseType: MessagesResponse.self) { result in
            completion(result.map { $0.messages })
        }
    }

    // A send request is deliberately issued once. Callers must not retry after a timeout,
    // because WhatsApp may have accepted the message even if the response was lost.
    func sendMessage(to chatID: String, text: String, clientMessageID: String, completion: @escaping (Result<SendMessageResponse, WhatsAppServiceError>) -> Void) {
        let url = baseURL
            .appendingPathComponent("api/v1/chats")
            .appendingPathComponent(chatID)
            .appendingPathComponent("messages")

        guard let token = try? keychainService.retrieveToken() else {
            completion(.failure(.noToken))
            return
        }

        let payload: [String: String] = [
            "message": text,
            "client_message_id": clientMessageID
        ]

        guard let body = try? JSONSerialization.data(withJSONObject: payload, options: []) else {
            completion(.failure(.invalidResponse))
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.httpBody = body
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 45

        session.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(.networkError(error)))
                return
            }

            guard let httpResponse = response as? HTTPURLResponse else {
                completion(.failure(.invalidResponse))
                return
            }

            guard 200...299 ~= httpResponse.statusCode else {
                let errorMessage = data.flatMap { String(data: $0, encoding: .utf8) } ?? "Unknown error"
                completion(.failure(.serverError(errorMessage)))
                return
            }

            guard let data = data else {
                completion(.failure(.invalidResponse))
                return
            }

            let decoder = JSONDecoder()
            decoder.keyDecodingStrategy = .convertFromSnakeCase

            do {
                let result = try decoder.decode(SendMessageResponse.self, from: data)
                completion(.success(result))
            } catch {
                completion(.failure(.decodingError(error)))
            }
        }.resume()
    }

    @discardableResult
    func fetchImage(id: String, thumbnail: Bool, completion: @escaping (Data?) -> Void) -> URLSessionDataTask? {
        guard id.count == 64, id.range(of: "^[a-f0-9]{64}$", options: .regularExpression) != nil,
              let token = try? keychainService.retrieveToken() else {
            completion(nil)
            return nil
        }
        let url = baseURL.appendingPathComponent("api/v1/media").appendingPathComponent(id).appendingPathComponent(thumbnail ? "thumbnail" : "image")
        var request = URLRequest(url: url)
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.timeoutInterval = 20
        request.cachePolicy = .reloadIgnoringLocalCacheData
        let task = session.dataTask(with: request) { data, response, error in
            guard error == nil, let http = response as? HTTPURLResponse,
                  http.statusCode == 200, http.mimeType == "image/jpeg",
                  let data = data, data.count <= 4_000_000 else {
                completion(nil)
                return
            }
            completion(data)
        }
        task.resume()
        return task
    }

    // MARK: - Private Helpers

    private func buildURL(path: String) -> URL {
        var components = URLComponents(url: baseURL.appendingPathComponent(path), resolvingAgainstBaseURL: false)
        return components?.url ?? URL(string: "https://example.com")!
    }

    private func performRequest<T: Decodable>(url: URL, responseType: T.Type, completion: @escaping (Result<T, WhatsAppServiceError>) -> Void) {
        guard let token = try? keychainService.retrieveToken() else {
            completion(.failure(.noToken))
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.timeoutInterval = 30

        session.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(.networkError(error)))
                return
            }

            guard let httpResponse = response as? HTTPURLResponse else {
                completion(.failure(.invalidResponse))
                return
            }

            guard 200...299 ~= httpResponse.statusCode else {
                let errorMessage = data.flatMap { String(data: $0, encoding: .utf8) } ?? "Unknown error"
                completion(.failure(.serverError(errorMessage)))
                return
            }

            guard let data = data else {
                completion(.failure(.invalidResponse))
                return
            }

            let decoder = JSONDecoder()
            decoder.keyDecodingStrategy = .convertFromSnakeCase

            do {
                let result = try decoder.decode(T.self, from: data)
                completion(.success(result))
            } catch {
                completion(.failure(.decodingError(error)))
            }
        }.resume()
    }
}
