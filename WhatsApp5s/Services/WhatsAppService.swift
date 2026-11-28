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
        // Default base URL - will be configured via KeychainService or environment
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

    // MARK: - Public API

    func health() async throws -> HealthResponse {
        let url = try buildURL(path: "/health")
        let response = try await performRequest(url: url, responseType: HealthResponse.self)
        return response
    }

    func status() async throws -> StatusResponse {
        let url = try buildURL(path: "/api/v1/status")
        let response = try await performRequest(url: url, responseType: StatusResponse.self)
        return response
    }

    func fetchChats() async throws -> [Chat] {
        let url = try buildURL(path: "/api/v1/chats")
        let response = try await performRequest(url: url, responseType: ChatsResponse.self)
        return response.chats
    }

    // MARK: - Private Helpers

    private func buildURL(path: String) throws -> URL {
        var components = URLComponents(url: baseURL.appendingPathComponent(path), resolvingAgainstBaseURL: false)
        guard let url = components?.url else {
            throw WhatsAppServiceError.invalidURL
        }
        return url
    }

    private func performRequest<T: Decodable>(url: URL, responseType: T.Type) async throws -> T {
        guard let token = try? keychainService.retrieveToken() else {
            throw WhatsAppServiceError.noToken
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.timeoutInterval = 30

        do {
            let (data, response) = try await session.data(for: request)

            guard let httpResponse = response as? HTTPURLResponse else {
                throw WhatsAppServiceError.invalidResponse
            }

            guard 200...299 ~= httpResponse.statusCode else {
                let errorMessage = String(data: data, encoding: .utf8) ?? "Unknown error"
                throw WhatsAppServiceError.serverError(errorMessage)
            }

            let decoder = JSONDecoder()
            decoder.keyDecodingStrategy = .convertFromSnakeCase

            do {
                return try decoder.decode(T.self, from: data)
            } catch {
                throw WhatsAppServiceError.decodingError(error)
            }
        } catch let error as WhatsAppServiceError {
            throw error
        } catch {
            throw WhatsAppServiceError.networkError(error)
        }
    }
}