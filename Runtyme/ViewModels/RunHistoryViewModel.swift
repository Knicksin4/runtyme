import Foundation

class RunHistoryViewModel: ObservableObject {
    @Published var runs: [Run] = []

    private let persistence = PersistenceManager.shared

    func load() {
        runs = persistence.loadRuns()
    }

    func delete(at offsets: IndexSet) {
        for index in offsets {
            persistence.deleteRun(id: runs[index].id)
        }
        load()
    }
}
