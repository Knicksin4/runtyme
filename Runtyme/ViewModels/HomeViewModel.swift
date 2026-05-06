import Foundation
import Combine

class HomeViewModel: ObservableObject {
    @Published var recentRuns: [Run] = []
    @Published var weeklyDistanceMeters: Double = 0
    @Published var totalRuns: Int = 0
    @Published var profile: UserProfile = UserProfile.default

    private let persistence = PersistenceManager.shared

    func load() {
        profile = persistence.loadProfile()
        let runs = persistence.loadRuns()
        recentRuns = Array(runs.prefix(3))
        totalRuns = runs.count
        weeklyDistanceMeters = persistence.thisWeekRuns().reduce(0) { $0 + $1.distanceMeters }
    }

    func formattedWeeklyDistance(unit: UnitPreference) -> String {
        switch unit {
        case .miles: return String(format: "%.1f mi", weeklyDistanceMeters / 1609.344)
        case .kilometers: return String(format: "%.1f km", weeklyDistanceMeters / 1000.0)
        }
    }
}
