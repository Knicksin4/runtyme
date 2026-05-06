import Foundation
import HealthKit
import CoreLocation

class HealthKitManager: ObservableObject {
    static let shared = HealthKitManager()

    @Published var isAuthorized = false

    private let store = HKHealthStore()

    private let writeTypes: Set<HKSampleType> = {
        var types = Set<HKSampleType>()
        if let workout = HKObjectType.workoutType() as? HKSampleType {
            types.insert(workout)
        }
        if let distance = HKObjectType.quantityType(forIdentifier: .distanceWalkingRunning) {
            types.insert(distance)
        }
        if let energy = HKObjectType.quantityType(forIdentifier: .activeEnergyBurned) {
            types.insert(energy)
        }
        return types
    }()

    private init() {
        checkAuthorization()
    }

    var isAvailable: Bool { HKHealthStore.isHealthDataAvailable() }

    func requestPermissions(completion: @escaping (Bool) -> Void) {
        guard isAvailable else {
            completion(false)
            return
        }
        store.requestAuthorization(toShare: writeTypes, read: []) { success, error in
            DispatchQueue.main.async {
                self.isAuthorized = success
                completion(success)
            }
        }
    }

    private func checkAuthorization() {
        guard isAvailable else { return }
        let status = store.authorizationStatus(for: HKObjectType.workoutType())
        isAuthorized = (status == .sharingAuthorized)
    }

    func saveRun(_ run: Run, completion: @escaping (Bool, Error?) -> Void) {
        guard isAvailable, isAuthorized else {
            completion(false, nil)
            return
        }

        let workout = HKWorkout(
            activityType: .running,
            start: run.startTime,
            end: run.endTime,
            duration: run.durationSeconds,
            totalEnergyBurned: nil,
            totalDistance: HKQuantity(unit: .meter(), doubleValue: run.distanceMeters),
            metadata: nil
        )

        store.save(workout) { success, error in
            guard success, error == nil else {
                completion(false, error)
                return
            }

            // TODO: Add HKWorkoutRouteBuilder to attach GPS polyline to the workout.
            // Requires adding com.apple.developer.healthkit.background-delivery entitlement
            // and enabling HealthKit capability in Xcode project settings.
            // Route saving skeleton:
            //   let routeBuilder = HKWorkoutRouteBuilder(healthStore: self.store, device: nil)
            //   routeBuilder.insertRouteData(locations) { ... }
            //   routeBuilder.finishRoute(with: workout, metadata: nil) { ... }

            self.saveDistanceSample(run: run, workout: workout, completion: completion)
        }
    }

    private func saveDistanceSample(run: Run, workout: HKWorkout, completion: @escaping (Bool, Error?) -> Void) {
        guard let distanceType = HKObjectType.quantityType(forIdentifier: .distanceWalkingRunning) else {
            completion(true, nil)
            return
        }

        let distance = HKQuantitySample(
            type: distanceType,
            quantity: HKQuantity(unit: .meter(), doubleValue: run.distanceMeters),
            start: run.startTime,
            end: run.endTime
        )

        store.add([distance], to: workout) { success, error in
            DispatchQueue.main.async {
                completion(success, error)
            }
        }
    }
}
