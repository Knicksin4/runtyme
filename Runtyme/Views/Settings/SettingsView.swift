import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var vm = SettingsViewModel()
    @State private var showClearConfirm = false

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()

                List {
                    // Units
                    Section {
                        Picker("Distance Units", selection: Binding(
                            get: { appState.unitPreference },
                            set: { appState.setUnitPreference($0) }
                        )) {
                            ForEach(UnitPreference.allCases, id: \.self) { pref in
                                Text(pref.label).tag(pref)
                            }
                        }
                        .pickerStyle(.segmented)
                        .listRowBackground(Color(.systemGray6))
                    } header: {
                        Text("Units")
                            .foregroundColor(.secondary)
                    }

                    // Permissions
                    Section {
                        HStack {
                            Label("Location", systemImage: "location.fill")
                            Spacer()
                            Text(vm.locationStatusLabel)
                                .foregroundColor(locationColor)
                                .font(.subheadline)
                        }
                        .listRowBackground(Color(.systemGray6))

                        HStack {
                            Label("Apple Health", systemImage: "heart.fill")
                            Spacer()
                            Text(vm.healthKitAuthorized ? "Connected" : "Not connected")
                                .foregroundColor(vm.healthKitAuthorized ? .green : .secondary)
                                .font(.subheadline)
                        }
                        .listRowBackground(Color(.systemGray6))

                        Button("Open Settings") {
                            vm.openSettings()
                        }
                        .foregroundColor(.green)
                        .listRowBackground(Color(.systemGray6))

                    } header: {
                        Text("Permissions")
                            .foregroundColor(.secondary)
                    }

                    // Data
                    Section {
                        Button("Clear All Run Data") {
                            showClearConfirm = true
                        }
                        .foregroundColor(.red)
                        .listRowBackground(Color(.systemGray6))
                    } header: {
                        Text("Data")
                            .foregroundColor(.secondary)
                    }

                    // About
                    Section {
                        HStack {
                            Text("Version")
                            Spacer()
                            Text("1.0.0 MVP")
                                .foregroundColor(.secondary)
                        }
                        .listRowBackground(Color(.systemGray6))
                    } header: {
                        Text("About")
                            .foregroundColor(.secondary)
                    }
                }
                .scrollContentBackground(.hidden)
                .background(Color.black)
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
        }
        .confirmationDialog("Clear all run data? This cannot be undone.", isPresented: $showClearConfirm, titleVisibility: .visible) {
            Button("Clear Data", role: .destructive) {
                appState.clearAllData()
            }
            Button("Cancel", role: .cancel) {}
        }
    }

    private var locationColor: Color {
        switch vm.locationStatus {
        case .authorizedAlways: return .green
        case .authorizedWhenInUse: return .yellow
        default: return .red
        }
    }
}
