import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var vm = ProfileViewModel()
    @State private var isEditingUsername = false
    @State private var draftUsername = ""

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 24) {
                    // Avatar + name
                    VStack(spacing: 12) {
                        ZStack {
                            Circle()
                                .fill(Color.green.opacity(0.2))
                                .frame(width: 88, height: 88)
                            Text(String(vm.profile.username.prefix(1)).uppercased())
                                .font(.system(size: 40, weight: .bold, design: .rounded))
                                .foregroundColor(.green)
                        }

                        if isEditingUsername {
                            HStack {
                                TextField("Username", text: $draftUsername)
                                    .textFieldStyle(.roundedBorder)
                                    .colorScheme(.dark)
                                Button("Save") {
                                    let trimmed = draftUsername.trimmingCharacters(in: .whitespaces)
                                    if !trimmed.isEmpty {
                                        vm.updateUsername(trimmed)
                                    }
                                    isEditingUsername = false
                                }
                                .foregroundColor(.green)
                            }
                            .padding(.horizontal, 40)
                        } else {
                            Button {
                                draftUsername = vm.profile.username
                                isEditingUsername = true
                            } label: {
                                HStack(spacing: 6) {
                                    Text(vm.profile.username)
                                        .font(.title2.bold())
                                    Image(systemName: "pencil")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                            .foregroundColor(.white)
                        }

                        Text("Running since \(joinYear)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding(.top, 24)

                    // Stats grid
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                        MetricCard(
                            title: "Total Distance",
                            value: vm.formattedTotalDistance(unit: appState.unitPreference),
                            subtitle: appState.unitPreference.abbreviation
                        )
                        MetricCard(
                            title: "Total Runs",
                            value: "\(vm.totalRuns)",
                            subtitle: "completed"
                        )
                        MetricCard(
                            title: "This Week",
                            value: vm.formattedWeeklyDistance(unit: appState.unitPreference),
                            subtitle: appState.unitPreference.abbreviation
                        )
                        MetricCard(
                            title: "Avg Pace",
                            value: vm.formattedAveragePace(unit: appState.unitPreference),
                            subtitle: "per \(appState.unitPreference.abbreviation)"
                        )
                    }

                    Spacer(minLength: 32)
                }
                .padding(.horizontal, 20)
            }
        }
        .navigationTitle("Profile")
        .navigationBarTitleDisplayMode(.large)
        .onAppear { vm.load() }
    }

    private var joinYear: String {
        let f = DateFormatter()
        f.dateFormat = "yyyy"
        return f.string(from: vm.profile.joinDate)
    }
}
