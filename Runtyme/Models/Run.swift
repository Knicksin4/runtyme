import Foundation

struct Run: Identifiable, Codable {
    var id: UUID
    var startTime: Date
    var endTime: Date
    var durationSeconds: Double
    var distanceMeters: Double
    var averagePaceSecondsPerKm: Double
    var routePoints: [RoutePoint]
    var createdAt: Date

    init(
        id: UUID = UUID(),
        startTime: Date,
        endTime: Date,
        durationSeconds: Double,
        distanceMeters: Double,
        averagePaceSecondsPerKm: Double,
        routePoints: [RoutePoint],
        createdAt: Date = Date()
    ) {
        self.id = id
        self.startTime = startTime
        self.endTime = endTime
        self.durationSeconds = durationSeconds
        self.distanceMeters = distanceMeters
        self.averagePaceSecondsPerKm = averagePaceSecondsPerKm
        self.routePoints = routePoints
        self.createdAt = createdAt
    }

    func distanceInMiles() -> Double { distanceMeters / 1609.344 }
    func distanceInKm() -> Double { distanceMeters / 1000.0 }

    func formattedDistance(unit: UnitPreference) -> String {
        switch unit {
        case .miles:
            return String(format: "%.2f mi", distanceInMiles())
        case .kilometers:
            return String(format: "%.2f km", distanceInKm())
        }
    }

    func formattedDuration() -> String {
        let h = Int(durationSeconds) / 3600
        let m = (Int(durationSeconds) % 3600) / 60
        let s = Int(durationSeconds) % 60
        if h > 0 {
            return String(format: "%d:%02d:%02d", h, m, s)
        }
        return String(format: "%d:%02d", m, s)
    }

    func formattedPace(unit: UnitPreference) -> String {
        let paceSeconds: Double
        switch unit {
        case .miles:
            paceSeconds = averagePaceSecondsPerKm * 1.60934
        case .kilometers:
            paceSeconds = averagePaceSecondsPerKm
        }
        let m = Int(paceSeconds) / 60
        let s = Int(paceSeconds) % 60
        return String(format: "%d:%02d / %@", m, s, unit.abbreviation)
    }

    // Computes per-km (or per-mile) splits from routePoints
    func computeSplits(unit: UnitPreference) -> [Split] {
        guard routePoints.count > 1 else { return [] }
        var splits: [Split] = []
        var splitDistance = 0.0
        var splitStart = routePoints[0]
        var splitStartTime = startTime
        let unitDistance = unit.metersPerUnit
        var splitIndex = 1

        for i in 1..<routePoints.count {
            let prev = routePoints[i - 1]
            let curr = routePoints[i]
            let d = prev.distance(to: curr)
            splitDistance += d

            if splitDistance >= unitDistance {
                let elapsed = curr.timestamp.timeIntervalSince(splitStartTime)
                splits.append(Split(index: splitIndex, durationSeconds: elapsed, unit: unit))
                splitIndex += 1
                splitDistance -= unitDistance
                splitStartTime = curr.timestamp
                splitStart = curr
            }
        }
        _ = splitStart
        return splits
    }
}

struct Split: Identifiable {
    let id = UUID()
    let index: Int
    let durationSeconds: Double
    let unit: UnitPreference

    var formattedPace: String {
        let m = Int(durationSeconds) / 60
        let s = Int(durationSeconds) % 60
        return String(format: "%d:%02d / %@", m, s, unit.abbreviation)
    }
}
