import Foundation
import Combine

class ActiveRunViewModel: ObservableObject {
    @Published var elapsedSeconds: Double = 0
    @Published var distanceMeters: Double = 0
    @Published var currentPace: Double = 0
    @Published var averagePace: Double = 0
    @Published var routePoints: [RoutePoint] = []
    @Published var runState: RunState = .idle
    @Published var completedRun: Run?
    @Published var showSummary = false

    private let tracker = RunTrackingService.shared
    private var cancellables = Set<AnyCancellable>()

    init() {
        tracker.$elapsedSeconds.assign(to: &$elapsedSeconds)
        tracker.$distanceMeters.assign(to: &$distanceMeters)
        tracker.$currentPaceSecondsPerKm.assign(to: &$currentPace)
        tracker.$averagePaceSecondsPerKm.assign(to: &$averagePace)
        tracker.$routePoints.assign(to: &$routePoints)
        tracker.$state.assign(to: &$runState)
    }

    func startRun() { tracker.startRun() }
    func pauseRun() { tracker.pauseRun() }
    func resumeRun() { tracker.resumeRun() }

    func finishRun() {
        completedRun = tracker.finishRun()
        showSummary = completedRun != nil
    }

    func cancelRun() { tracker.cancelRun() }

    var formattedElapsed: String {
        let h = Int(elapsedSeconds) / 3600
        let m = (Int(elapsedSeconds) % 3600) / 60
        let s = Int(elapsedSeconds) % 60
        if h > 0 { return String(format: "%d:%02d:%02d", h, m, s) }
        return String(format: "%02d:%02d", m, s)
    }

    func formattedDistance(unit: UnitPreference) -> String {
        switch unit {
        case .miles: return String(format: "%.2f", distanceMeters / 1609.344)
        case .kilometers: return String(format: "%.2f", distanceMeters / 1000.0)
        }
    }

    func formattedPace(seconds: Double, unit: UnitPreference) -> String {
        guard seconds > 0 && seconds < 3600 else { return "--:--" }
        let adjusted: Double
        switch unit {
        case .miles: adjusted = seconds * 1.60934
        case .kilometers: adjusted = seconds
        }
        let m = Int(adjusted) / 60
        let s = Int(adjusted) % 60
        return String(format: "%d:%02d", m, s)
    }
}
