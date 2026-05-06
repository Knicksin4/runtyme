import Foundation

class RunDetailViewModel: ObservableObject {
    @Published var run: Run
    @Published var splits: [Split] = []

    private let persistence = PersistenceManager.shared

    init(run: Run) {
        self.run = run
    }

    func loadSplits(unit: UnitPreference) {
        splits = run.computeSplits(unit: unit)
    }

    func deleteRun(completion: @escaping () -> Void) {
        persistence.deleteRun(id: run.id)
        completion()
    }
}
