import Foundation

struct UserProfile: Codable {
    var id: UUID
    var username: String
    var joinDate: Date

    init(id: UUID = UUID(), username: String = "Runner", joinDate: Date = Date()) {
        self.id = id
        self.username = username
        self.joinDate = joinDate
    }

    static let `default` = UserProfile()
}
