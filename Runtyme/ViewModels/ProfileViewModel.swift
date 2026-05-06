import Foundation

class ProfileViewModel: ObservableObject {
    @Published var profile = UserProfile.default
    @Published var totalRuns = 0
    @Published var totalDistanceMeters = 0.0
    @Published var weeklyDistanceMeters = 0.0
    @Published var averagePaceSecondsPerKm = 0.0

    private let persistence = PersistenceManager.shared

    func load() {
        profile = persistence.loadProfile()
        let runs = persistence.loadRuns()
        totalRuns = runs.count
        totalDistanceMeters = persistence.totalDistanceMeters()
        weeklyDistanceMeters = persistence.thisWeekRuns().reduce(0) { $0 + $1.distanceMeters }
        averagePaceSecondsPerKm = persistence.averagePaceSecondsPerKm()
    }

    func updateUsername(_ name: String) {
        var updated = profile
        updated.username = name
        persistence.saveProfile(updated)
        profile = updated
    }

    func formattedTotalDistance(unit: UnitPreference) -> String {
        switch unit {
        case .miles: return String(format: "%.1f mi", totalDistanceMeters / 1609.344)
        case .kilometers: return String(format: "%.1f km", totalDistanceMeters / 1000.0)
        }
    }

    func formattedWeeklyDistance(unit: UnitPreference) -> String {
        switch unit {
        case .miles: return String(format: "%.1f mi", weeklyDistanceMeters / 1609.344)
        case .kilometers: return String(format: "%.1f km", weeklyDistanceMeters / 1000.0)
        }
    }

    func formattedAveragePace(unit: UnitPreference) -> String {
        guard averagePaceSecondsPerKm > 0 else { return "--:--" }
        let pace: Double
        switch unit {
        case .miles: pace = averagePaceSecondsPerKm * 1.60934
        case .kilometers: pace = averagePaceSecondsPerKm
        }
        let m = Int(pace) / 60
        let s = Int(pace) % 60
        return String(format: "%d:%02d / %@", m, s, unit.abbreviation)
    }
}
