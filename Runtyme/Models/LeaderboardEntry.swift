import Foundation

struct LeaderboardEntry: Identifiable, Codable {
    var id: UUID
    var username: String
    var weeklyDistanceMeters: Double
    var isCurrentUser: Bool

    init(id: UUID = UUID(), username: String, weeklyDistanceMeters: Double, isCurrentUser: Bool = false) {
        self.id = id
        self.username = username
        self.weeklyDistanceMeters = weeklyDistanceMeters
        self.isCurrentUser = isCurrentUser
    }

    func weeklyDistanceMiles() -> Double { weeklyDistanceMeters / 1609.344 }
    func weeklyDistanceKm() -> Double { weeklyDistanceMeters / 1000.0 }

    func formattedDistance(unit: UnitPreference) -> String {
        switch unit {
        case .miles: return String(format: "%.1f mi", weeklyDistanceMiles())
        case .kilometers: return String(format: "%.1f km", weeklyDistanceKm())
        }
    }
}
