import Foundation

class RunSummaryViewModel: ObservableObject {
    @Published var isSaving = false
    @Published var saveError: String?
    @Published var saved = false

    let run: Run
    private let persistence = PersistenceManager.shared
    private let healthKit = HealthKitManager.shared

    init(run: Run) {
        self.run = run
    }

    func saveRun(completion: @escaping () -> Void) {
        isSaving = true
        persistence.saveRun(run)

        if healthKit.isAuthorized {
            healthKit.saveRun(run) { [weak self] success, error in
                DispatchQueue.main.async {
                    self?.isSaving = false
                    if let error = error {
                        self?.saveError = error.localizedDescription
                    } else {
                        self?.saved = true
                        completion()
                    }
                }
            }
        } else {
            isSaving = false
            saved = true
            completion()
        }
    }
}
