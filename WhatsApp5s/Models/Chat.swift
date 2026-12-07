import Foundation

struct Chat: Codable, Identifiable, Equatable {
    let id: String
    let title: String
    let unreadCount: Int
    let pinned: Bool
    let muted: Bool
    let avatarId: String?

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case unreadCount
        case pinned
        case muted
        case avatarId
    }
}