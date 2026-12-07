import Foundation

struct HealthResponse: Codable {
    let status: String
}

struct StatusResponse: Codable {
    let connected: Bool
    let platform: String?
    let pushToken: String?
}

struct ChatsResponse: Codable {
    let success: Bool
    let chats: [Chat]
}

struct MessagesResponse: Codable {
    let success: Bool
    let messages: [Message]
}

struct SendMessageResponse: Codable {
    let success: Bool
    let messageId: String?
    let status: String?
    var ack: Int? = nil
}
