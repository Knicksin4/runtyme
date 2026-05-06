import Foundation
import CoreLocation
import Combine

class OnboardingViewModel: ObservableObject {
    @Published var locationStatus: CLAuthorizationStatus = .notDetermined
    @Published var healthKitAuthorized = false
    @Published var currentPage = 0

    private let locationManager = LocationManager.shared
    private let healthKit = HealthKitManager.shared
    private var cancellables = Set<AnyCancellable>()

    init() {
        locationManager.$authorizationStatus
            .receive(on: RunLoop.main)
            .assign(to: &$locationStatus)
    }

    func requestLocation() {
        locationManager.requestPermissions()
    }

    func requestHealthKit(completion: @escaping () -> Void) {
        healthKit.requestPermissions { [weak self] granted in
            self?.healthKitAuthorized = granted
            completion()
        }
    }

    var locationGranted: Bool {
        locationStatus == .authorizedAlways || locationStatus == .authorizedWhenInUse
    }
}
