import SwiftUI
import Combine

enum AppTab {
    case home, history, profile, leaderboard, settings
}

class AppState: ObservableObject {
    @Published var hasCompletedOnboarding: Bool
    @Published var selectedTab: AppTab = .home
    @Published var unitPreference: UnitPreference = .miles

    private let defaults = UserDefaults.standard

    init() {
        self.hasCompletedOnboarding = defaults.bool(forKey: "hasCompletedOnboarding")
        if let raw = defaults.string(forKey: "unitPreference"),
           let pref = UnitPreference(rawValue: raw) {
            self.unitPreference = pref
        }
    }

    func completeOnboarding() {
        hasCompletedOnboarding = true
        defaults.set(true, forKey: "hasCompletedOnboarding")
    }

    func setUnitPreference(_ pref: UnitPreference) {
        unitPreference = pref
        defaults.set(pref.rawValue, forKey: "unitPreference")
    }

    func clearAllData() {
        PersistenceManager.shared.clearAllRuns()
        hasCompletedOnboarding = false
        defaults.set(false, forKey: "hasCompletedOnboarding")
    }
}

enum UnitPreference: String, CaseIterable {
    case miles, kilometers

    var label: String {
        switch self {
        case .miles: return "Miles"
        case .kilometers: return "Kilometers"
        }
    }

    var abbreviation: String {
        switch self {
        case .miles: return "mi"
        case .kilometers: return "km"
        }
    }

    var metersPerUnit: Double {
        switch self {
        case .miles: return 1609.344
        case .kilometers: return 1000.0
        }
    }
}
