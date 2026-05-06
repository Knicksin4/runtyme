import SwiftUI

struct ActiveRunView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var vm = ActiveRunViewModel()
    @State private var showFinishConfirm = false
    @State private var showCancelConfirm = false

    var onDismiss: () -> Void

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            if vm.showSummary, let run = vm.completedRun {
                RunSummaryView(run: run, onDone: onDismiss)
                    .environmentObject(appState)
            } else {
                runTrackingContent
            }
        }
        .onAppear {
            if vm.runState == .idle {
                vm.startRun()
            }
        }
    }

    private var runTrackingContent: some View {
        VStack(spacing: 0) {
            // Live map
            if vm.routePoints.count > 1 {
                RouteMapView(routePoints: vm.routePoints, showsUserLocation: true)
                    .frame(height: 220)
                    .cornerRadius(20)
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
            } else {
                mapPlaceholder
            }

            ScrollView {
                VStack(spacing: 20) {
                    // Timer
                    VStack(spacing: 4) {
                        Text(vm.formattedElapsed)
                            .font(.system(size: 72, weight: .black, design: .rounded))
                            .foregroundColor(.white)
                            .monospacedDigit()
                        Text("Duration")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .textCase(.uppercase)
                            .tracking(1.5)
                    }
                    .padding(.top, 8)

                    // Distance + Pace row
                    HStack(spacing: 16) {
                        LargeMetricCard(
                            title: "Distance",
                            value: vm.formattedDistance(unit: appState.unitPreference),
                            unit: appState.unitPreference.abbreviation
                        )
                        LargeMetricCard(
                            title: "Avg Pace",
                            value: vm.formattedPace(seconds: vm.averagePace, unit: appState.unitPreference),
                            unit: "/ \(appState.unitPreference.abbreviation)"
                        )
                    }

                    // Current pace
                    MetricCard(
                        title: "Current Pace",
                        value: vm.formattedPace(seconds: vm.currentPace, unit: appState.unitPreference),
                        subtitle: "per \(appState.unitPreference.abbreviation)"
                    )

                    // Controls
                    runControls

                    Spacer(minLength: 32)
                }
                .padding(.horizontal, 20)
            }
        }
    }

    private var mapPlaceholder: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(.systemGray6))
                .frame(height: 180)
            VStack(spacing: 8) {
                Image(systemName: "location.circle")
                    .font(.largeTitle)
                    .foregroundColor(.secondary)
                Text("Acquiring GPS...")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 20)
    }

    @ViewBuilder
    private var runControls: some View {
        switch vm.runState {
        case .active:
            HStack(spacing: 16) {
                CTAButton(title: "Pause", icon: "pause.fill", style: .secondary) {
                    vm.pauseRun()
                }
                CTAButton(title: "Finish", icon: "flag.fill") {
                    showFinishConfirm = true
                }
            }
            .confirmationDialog("Finish this run?", isPresented: $showFinishConfirm, titleVisibility: .visible) {
                Button("Finish Run") { vm.finishRun() }
                Button("Cancel", role: .cancel) {}
            }

        case .paused:
            VStack(spacing: 12) {
                Text("Run Paused")
                    .font(.headline)
                    .foregroundColor(.secondary)
                HStack(spacing: 16) {
                    CTAButton(title: "Resume", icon: "play.fill") {
                        vm.resumeRun()
                    }
                    CTAButton(title: "End", icon: "stop.fill", style: .destructive) {
                        showFinishConfirm = true
                    }
                }
                Button("Discard Run") {
                    showCancelConfirm = true
                }
                .foregroundColor(.red)
            }
            .confirmationDialog("Finish this run?", isPresented: $showFinishConfirm, titleVisibility: .visible) {
                Button("Finish Run") { vm.finishRun() }
                Button("Cancel", role: .cancel) {}
            }
            .confirmationDialog("Discard this run?", isPresented: $showCancelConfirm, titleVisibility: .visible) {
                Button("Discard", role: .destructive) {
                    vm.cancelRun()
                    onDismiss()
                }
                Button("Cancel", role: .cancel) {}
            }

        default:
            EmptyView()
        }
    }
}
