import Foundation

struct Message: Codable, Identifiable, Equatable {
    let id: String
    let body: String
    let timestamp: TimeInterval?
    let fromMe: Bool
    let senderName: String?
    let mediaId: String?
    var ack: Int? = nil
}
