import Foundation
import CoreLocation
import Combine
import UIKit

class SettingsViewModel: ObservableObject {
    @Published var locationStatus: CLAuthorizationStatus = .notDetermined
    @Published var healthKitAuthorized = false
    @Published var showClearConfirmation = false

    /// Mirrors RunMilestoneManager.testingDefaultsKey — toggled in the DEBUG Settings section.
    @Published var milestoneTestingEnabled: Bool {
        didSet { UserDefaults.standard.set(milestoneTestingEnabled, forKey: RunMilestoneManager.testingDefaultsKey) }
    }

    var milestoneDistanceLabel: String {
        if RunMilestoneManager.compileTimeTestingOverride {
            return "0.05 mi (compile-time override)"
        }
        return milestoneTestingEnabled ? "0.05 mi (testing)" : "1.0 mi (production)"
    }

    private let locationManager = LocationManager.shared
    private let healthKit = HealthKitManager.shared
    private var cancellables = Set<AnyCancellable>()

    init() {
        milestoneTestingEnabled = UserDefaults.standard.bool(forKey: RunMilestoneManager.testingDefaultsKey)

        locationManager.$authorizationStatus
            .receive(on: RunLoop.main)
            .assign(to: &$locationStatus)

        healthKit.$isAuthorized
            .receive(on: RunLoop.main)
            .assign(to: &$healthKitAuthorized)
    }

    var locationStatusLabel: String {
        switch locationStatus {
        case .authorizedAlways: return "Always"
        case .authorizedWhenInUse: return "While Using"
        case .denied: return "Denied"
        case .restricted: return "Restricted"
        case .notDetermined: return "Not Set"
        @unknown default: return "Unknown"
        }
    }

    var locationStatusColor: String {
        switch locationStatus {
        case .authorizedAlways: return "green"
        case .authorizedWhenInUse: return "yellow"
        default: return "red"
        }
    }

    func openSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
        }
    }
}
