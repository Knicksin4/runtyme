import Foundation

// Mock leaderboard provider. Replace fetchEntries() with a real API call
// when a backend is available. The ViewModel is already structured for async replacement.
class LeaderboardProvider {
    static let shared = LeaderboardProvider()
    private init() {}

    func fetchEntries(currentUsername: String, currentWeeklyMeters: Double) -> [LeaderboardEntry] {
        let mocks: [(String, Double)] = [
            ("Alex R.", 45_000),
            ("Jordan M.", 38_000),
            ("Sam K.", 32_500),
            ("Casey L.", 28_200),
            ("Morgan P.", 21_000),
            ("Taylor B.", 18_600),
            ("Riley W.", 14_900),
        ]

        var entries: [LeaderboardEntry] = mocks.map {
            LeaderboardEntry(username: $0.0, weeklyDistanceMeters: $0.1)
        }

        entries.append(LeaderboardEntry(
            username: currentUsername,
            weeklyDistanceMeters: currentWeeklyMeters,
            isCurrentUser: true
        ))

        return entries.sorted { $0.weeklyDistanceMeters > $1.weeklyDistanceMeters }
    }
}
