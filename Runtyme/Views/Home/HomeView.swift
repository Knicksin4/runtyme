import SwiftUI

struct HomeView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var vm = HomeViewModel()
    @State private var showActiveRun = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // Header
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Good \(greeting),")
                                .foregroundColor(.secondary)
                            Text(vm.profile.username)
                                .font(.title.bold())
                        }
                        Spacer()
                        NavigationLink(destination: ProfileView()) {
                            ZStack {
                                Circle()
                                    .fill(Color.green.opacity(0.2))
                                    .frame(width: 44, height: 44)
                                Text(String(vm.profile.username.prefix(1)))
                                    .font(.headline)
                                    .foregroundColor(.green)
                            }
                        }
                    }

                    // Weekly summary card
                    VStack(alignment: .leading, spacing: 12) {
                        Text("This week")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .textCase(.uppercase)
                            .tracking(1)

                        HStack(spacing: 16) {
                            weekStat(value: vm.formattedWeeklyDistance(unit: appState.unitPreference), label: "Distance")
                            Divider().frame(height: 40)
                            weekStat(value: "\(vm.totalRuns)", label: "Total Runs")
                        }
                    }
                    .padding(20)
                    .background(Color(.systemGray6))
                    .cornerRadius(20)

                    // Start run CTA
                    Button {
                        showActiveRun = true
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Ready to run?")
                                    .font(.headline)
                                    .foregroundColor(.black)
                                Text("Tap to start tracking")
                                    .font(.subheadline)
                                    .foregroundColor(.black.opacity(0.6))
                            }
                            Spacer()
                            ZStack {
                                Circle()
                                    .fill(Color.black.opacity(0.15))
                                    .frame(width: 52, height: 52)
                                Image(systemName: "play.fill")
                                    .font(.title2)
                                    .foregroundColor(.black)
                            }
                        }
                        .padding(20)
                        .background(Color.green)
                        .cornerRadius(20)
                    }

                    // Recent runs
                    if !vm.recentRuns.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Text("Recent Runs")
                                    .font(.headline)
                                Spacer()
                                NavigationLink("See all", destination: RunHistoryView())
                                    .font(.subheadline)
                                    .foregroundColor(.green)
                            }

                            ForEach(vm.recentRuns) { run in
                                NavigationLink(destination: RunDetailView(run: run)) {
                                    RunCard(run: run, unit: appState.unitPreference)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    } else {
                        emptyState
                    }
                }
                .padding(20)
            }
            .navigationBarHidden(true)
            .background(Color.black.ignoresSafeArea())
        }
        .onAppear { vm.load() }
        .fullScreenCover(isPresented: $showActiveRun) {
            ActiveRunView(onDismiss: {
                showActiveRun = false
                vm.load()
            })
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "figure.run.circle")
                .font(.system(size: 52))
                .foregroundColor(.secondary)
            Text("No runs yet")
                .font(.headline)
                .foregroundColor(.secondary)
            Text("Start your first run to see your history here.")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(40)
    }

    private func weekStat(value: String, label: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(value)
                .font(.system(size: 22, weight: .bold, design: .rounded))
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return "morning"
        case 12..<17: return "afternoon"
        default: return "evening"
        }
    }
}
