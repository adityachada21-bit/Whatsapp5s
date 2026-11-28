import Foundation
import Security

enum KeychainError: Error {
    case itemNotFound
    case unexpectedItemStatus
    case dataConversionFailed
    case invalidValue
    case serviceUnavailable
}

class KeychainService {

    static let shared = KeychainService()
    private let service = "WhatsApp5s"
    private let tokenKey = "api_token"

    private init() {}

    // MARK: - Public API

    func storeToken(_ token: String) throws {
        let query = buildQuery(forKey: tokenKey)
        let tokenData = Data(token.utf8)

        let attributesToUpdate: [String: Any] = [kSecValueData as String: tokenData]

        let result = SecItemAdd(query as CFDictionary, nil)

        if result == errSecDuplicateItem {
            let status = SecItemUpdate(query as CFDictionary, attributesToUpdate as CFDictionary)
            guard status == errSecSuccess else {
                throw KeychainError.unexpectedItemStatus
            }
        } else if result != errSecSuccess {
            throw KeychainError.unexpectedItemStatus
        }
    }

    func retrieveToken() throws -> String {
        let query = buildQuery(forKey: tokenKey, shouldReturnData: true, shouldLimit: true)
        var result: AnyObject?

        let status = SecItemCopyMatching(query as CFDictionary, &result)

        guard status != errSecItemNotFound else {
            throw KeychainError.itemNotFound
        }

        guard status == errSecSuccess else {
            throw KeychainError.serviceUnavailable
        }

        guard let data = result as? Data,
              let token = String(data: data, encoding: .utf8) else {
            throw KeychainError.dataConversionFailed
        }

        return token
    }

    func deleteToken() throws {
        let query = buildQuery(forKey: tokenKey)
        let status = SecItemDelete(query as CFDictionary)

        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw KeychainError.unexpectedItemStatus
        }
    }

    // MARK: - Private Helpers

    private func buildQuery(forKey key: String, shouldReturnData: Bool = false, shouldLimit: Bool = false) -> [String: Any] {
        var query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key
        ]

        if shouldReturnData {
            query[kSecReturnData as String] = true
        }

        if shouldLimit {
            query[kSecMatchLimit as String] = kSecMatchLimitOne
        }

        return query
    }
}