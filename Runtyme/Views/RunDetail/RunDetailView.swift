import SwiftUI

struct RunDetailView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var vm: RunDetailViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showDeleteConfirm = false

    init(run: Run) {
        _vm = StateObject(wrappedValue: RunDetailViewModel(run: run))
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 24) {
                    // Route map
                    if vm.run.routePoints.count > 1 {
                        RouteMapView(routePoints: vm.run.routePoints)
                            .frame(height: 260)
                            .cornerRadius(20)
                    } else {
                        ZStack {
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color(.systemGray6))
                                .frame(height: 180)
                            VStack(spacing: 8) {
                                Image(systemName: "map.fill")
                                    .font(.largeTitle)
                                    .foregroundColor(.secondary)
                                Text("No route data")
                                    .foregroundColor(.secondary)
                            }
                        }
                    }

                    // Stats
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                        MetricCard(
                            title: "Distance",
                            value: vm.run.formattedDistance(unit: appState.unitPreference),
                            subtitle: appState.unitPreference.abbreviation
                        )
                        MetricCard(
                            title: "Duration",
                            value: vm.run.formattedDuration(),
                            subtitle: "total time"
                        )
                        MetricCard(
                            title: "Avg Pace",
                            value: vm.run.formattedPace(unit: appState.unitPreference),
                            subtitle: "per \(appState.unitPreference.abbreviation)"
                        )
                        MetricCard(
                            title: "Date",
                            value: shortDate,
                            subtitle: shortTime
                        )
                    }

                    // Splits
                    if !vm.splits.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Splits")
                                .font(.headline)

                            ForEach(vm.splits) { split in
                                HStack {
                                    Text("Mile \(split.index)")
                                        .foregroundColor(.secondary)
                                    Spacer()
                                    Text(split.formattedPace)
                                        .font(.subheadline.monospacedDigit())
                                }
                                .padding(.vertical, 8)
                                .padding(.horizontal, 16)
                                .background(Color(.systemGray6))
                                .cornerRadius(12)
                            }
                        }
                    }

                    CTAButton(title: "Delete Run", icon: "trash", style: .destructive) {
                        showDeleteConfirm = true
                    }
                    .padding(.bottom, 32)
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
            }
        }
        .navigationTitle(headerTitle)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { vm.loadSplits(unit: appState.unitPreference) }
        .confirmationDialog("Delete this run?", isPresented: $showDeleteConfirm, titleVisibility: .visible) {
            Button("Delete", role: .destructive) {
                vm.deleteRun { dismiss() }
            }
            Button("Cancel", role: .cancel) {}
        }
    }

    private var headerTitle: String {
        let f = DateFormatter()
        f.dateStyle = .medium
        return f.string(from: vm.run.startTime)
    }

    private var shortDate: String {
        let f = DateFormatter()
        f.dateFormat = "MMM d"
        return f.string(from: vm.run.startTime)
    }

    private var shortTime: String {
        let f = DateFormatter()
        f.timeStyle = .short
        return f.string(from: vm.run.startTime)
    }
}
