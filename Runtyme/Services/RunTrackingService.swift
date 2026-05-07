import Foundation
import CoreLocation
import Combine

enum RunState {
    case idle, active, paused, finished
}

class RunTrackingService: ObservableObject {
    static let shared = RunTrackingService()

    @Published var state: RunState = .idle
    @Published var elapsedSeconds: Double = 0
    @Published var distanceMeters: Double = 0
    @Published var currentPaceSecondsPerKm: Double = 0
    @Published var averagePaceSecondsPerKm: Double = 0
    @Published var routePoints: [RoutePoint] = []

    private var startTime: Date?
    private var pauseTime: Date?
    private var totalPausedSeconds: Double = 0
    private var timer: Timer?
    private var lastLocation: CLLocation?
    private var recentDistances: [Double] = []
    private var recentTimes: [Double] = []

    private let locationManager = LocationManager.shared

    private init() {}

    func startRun() {
        reset()
        startTime = Date()
        state = .active
        startTimer()
        locationManager.onLocationUpdate = { [weak self] location in
            self?.handleLocation(location)
        }
        locationManager.startTracking()
    }

    func pauseRun() {
        guard state == .active else { return }
        state = .paused
        pauseTime = Date()
        stopTimer()
        locationManager.stopTracking()
    }

    func resumeRun() {
        guard state == .paused else { return }
        if let pause = pauseTime {
            totalPausedSeconds += Date().timeIntervalSince(pause)
        }
        pauseTime = nil
        state = .active
        startTimer()
        locationManager.startTracking()
        lastLocation = nil
    }

    func finishRun() -> Run? {
        guard let start = startTime, state != .idle else { return nil }
        let end = Date()
        stopTimer()
        locationManager.stopTracking()
        locationManager.onLocationUpdate = nil
        state = .finished

        let duration = end.timeIntervalSince(start) - totalPausedSeconds
        let avgPace = distanceMeters > 0 ? (duration / (distanceMeters / 1000.0)) : 0

        return Run(
            startTime: start,
            endTime: end,
            durationSeconds: max(duration, 0),
            distanceMeters: distanceMeters,
            averagePaceSecondsPerKm: avgPace,
            routePoints: routePoints
        )
    }

    func cancelRun() {
        stopTimer()
        locationManager.stopTracking()
        locationManager.onLocationUpdate = nil
        reset()
    }

    private func handleLocation(_ location: CLLocation) {
        let point = RoutePoint(from: location)

        if let last = lastLocation {
            let delta = location.distance(from: last)
            let timeDelta = location.timestamp.timeIntervalSince(last.timestamp)
            distanceMeters += delta

            if timeDelta > 0 && delta > 0 {
                let instantPace = timeDelta / (delta / 1000.0)
                recentDistances.append(delta)
                recentTimes.append(timeDelta)
                if recentDistances.count > 10 {
                    recentDistances.removeFirst()
                    recentTimes.removeFirst()
                }
                let rollingDist = recentDistances.reduce(0, +)
                let rollingTime = recentTimes.reduce(0, +)
                if rollingDist > 0 {
                    currentPaceSecondsPerKm = rollingTime / (rollingDist / 1000.0)
                }
                _ = instantPace
            }

            if distanceMeters > 0 {
                averagePaceSecondsPerKm = elapsedSeconds / (distanceMeters / 1000.0)
            }

            RunMilestoneManager.shared.update(
                totalDistanceMeters: distanceMeters,
                elapsedSeconds: elapsedSeconds
            )
        }

        routePoints.append(point)
        lastLocation = location
    }

    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self, let start = self.startTime else { return }
            self.elapsedSeconds = Date().timeIntervalSince(start) - self.totalPausedSeconds
        }
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    private func reset() {
        state = .idle
        elapsedSeconds = 0
        distanceMeters = 0
        currentPaceSecondsPerKm = 0
        averagePaceSecondsPerKm = 0
        routePoints = []
        startTime = nil
        pauseTime = nil
        totalPausedSeconds = 0
        lastLocation = nil
        recentDistances = []
        recentTimes = []
        RunMilestoneManager.shared.reset()
    }
}
