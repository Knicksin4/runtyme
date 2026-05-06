import Foundation

class LeaderboardViewModel: ObservableObject {
    @Published var entries: [LeaderboardEntry] = []
    @Published var isLoading = false

    private let provider = LeaderboardProvider.shared
    private let persistence = PersistenceManager.shared

    func load() {
        isLoading = true
        let profile = persistence.loadProfile()
        let weeklyMeters = persistence.thisWeekRuns().reduce(0) { $0 + $1.distanceMeters }
        // Simulated async fetch — swap provider.fetchEntries with a real API call later
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
            guard let self = self else { return }
            self.entries = self.provider.fetchEntries(
                currentUsername: profile.username,
                currentWeeklyMeters: weeklyMeters
            )
            self.isLoading = false
        }
    }
}
