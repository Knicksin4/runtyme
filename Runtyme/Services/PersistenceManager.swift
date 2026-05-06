import Foundation

class PersistenceManager {
    static let shared = PersistenceManager()

    private let runsKey = "savedRuns"
    private let profileKey = "userProfile"
    private let defaults = UserDefaults.standard

    private init() {}

    // MARK: - Runs

    func saveRun(_ run: Run) {
        var runs = loadRuns()
        runs.append(run)
        persist(runs)
    }

    func loadRuns() -> [Run] {
        guard let data = defaults.data(forKey: runsKey),
              let runs = try? JSONDecoder().decode([Run].self, from: data) else {
            return []
        }
        return runs.sorted { $0.startTime > $1.startTime }
    }

    func deleteRun(id: UUID) {
        var runs = loadRuns()
        runs.removeAll { $0.id == id }
        persist(runs)
    }

    func clearAllRuns() {
        defaults.removeObject(forKey: runsKey)
    }

    private func persist(_ runs: [Run]) {
        if let data = try? JSONEncoder().encode(runs) {
            defaults.set(data, forKey: runsKey)
        }
    }

    // MARK: - Profile

    func saveProfile(_ profile: UserProfile) {
        if let data = try? JSONEncoder().encode(profile) {
            defaults.set(data, forKey: profileKey)
        }
    }

    func loadProfile() -> UserProfile {
        guard let data = defaults.data(forKey: profileKey),
              let profile = try? JSONDecoder().decode(UserProfile.self, from: data) else {
            return UserProfile.default
        }
        return profile
    }

    // MARK: - Stats

    func thisWeekRuns() -> [Run] {
        let calendar = Calendar.current
        let startOfWeek = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: Date())) ?? Date()
        return loadRuns().filter { $0.startTime >= startOfWeek }
    }

    func totalDistanceMeters() -> Double {
        loadRuns().reduce(0) { $0 + $1.distanceMeters }
    }

    func averagePaceSecondsPerKm() -> Double {
        let runs = loadRuns()
        guard !runs.isEmpty else { return 0 }
        return runs.reduce(0) { $0 + $1.averagePaceSecondsPerKm } / Double(runs.count)
    }
}
