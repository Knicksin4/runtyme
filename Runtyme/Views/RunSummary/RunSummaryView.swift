import SwiftUI

struct RunSummaryView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var vm: RunSummaryViewModel
    @State private var showDiscardConfirm = false

    let onDone: () -> Void

    init(run: Run, onDone: @escaping () -> Void) {
        _vm = StateObject(wrappedValue: RunSummaryViewModel(run: run))
        self.onDone = onDone
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 4) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 52))
                            .foregroundColor(.green)
                        Text("Run Complete!")
                            .font(.title.bold())
                        Text(formattedDate)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding(.top, 32)

                    // Route map
                    if vm.run.routePoints.count > 1 {
                        RouteMapView(routePoints: vm.run.routePoints)
                            .frame(height: 240)
                            .cornerRadius(20)
                    }

                    // Stats grid
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                        MetricCard(
                            title: "Distance",
                            value: vm.run.formattedDistance(unit: appState.unitPreference),
                            subtitle: appState.unitPreference.abbreviation
                        )
                        MetricCard(
                            title: "Duration",
                            value: vm.run.formattedDuration(),
                            subtitle: "hh:mm:ss"
                        )
                        MetricCard(
                            title: "Avg Pace",
                            value: vm.run.formattedPace(unit: appState.unitPreference),
                            subtitle: "per \(appState.unitPreference.abbreviation)"
                        )
                        MetricCard(
                            title: "GPS Points",
                            value: "\(vm.run.routePoints.count)",
                            subtitle: "tracked"
                        )
                    }

                    if let error = vm.saveError {
                        Text("Save error: \(error)")
                            .foregroundColor(.red)
                            .font(.caption)
                    }

                    // Actions
                    VStack(spacing: 12) {
                        CTAButton(title: vm.isSaving ? "Saving..." : "Save Run", icon: "checkmark") {
                            guard !vm.isSaving else { return }
                            vm.saveRun { onDone() }
                        }

                        Button("Discard Run") {
                            showDiscardConfirm = true
                        }
                        .foregroundColor(.red)
                        .font(.headline)
                    }
                    .padding(.bottom, 32)
                }
                .padding(.horizontal, 20)
            }
        }
        .confirmationDialog("Discard this run?", isPresented: $showDiscardConfirm, titleVisibility: .visible) {
            Button("Discard", role: .destructive) { onDone() }
            Button("Cancel", role: .cancel) {}
        }
    }

    private var formattedDate: String {
        let f = DateFormatter()
        f.dateStyle = .long
        f.timeStyle = .short
        return f.string(from: vm.run.startTime)
    }
}
