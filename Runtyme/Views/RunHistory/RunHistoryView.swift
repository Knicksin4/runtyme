import SwiftUI

struct RunHistoryView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var vm = RunHistoryViewModel()

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            if vm.runs.isEmpty {
                VStack(spacing: 16) {
                    Image(systemName: "figure.run.circle")
                        .font(.system(size: 64))
                        .foregroundColor(.secondary)
                    Text("No runs yet")
                        .font(.title3.bold())
                        .foregroundColor(.secondary)
                    Text("Complete a run and save it to see it here.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(40)
            } else {
                List {
                    ForEach(vm.runs) { run in
                        NavigationLink(destination: RunDetailView(run: run)) {
                            RunCard(run: run, unit: appState.unitPreference)
                        }
                        .listRowBackground(Color.black)
                        .listRowSeparator(.hidden)
                        .listRowInsets(EdgeInsets(top: 6, leading: 20, bottom: 6, trailing: 20))
                    }
                    .onDelete(perform: vm.delete)
                }
                .listStyle(.plain)
                .background(Color.black)
            }
        }
        .navigationTitle("Run History")
        .navigationBarTitleDisplayMode(.large)
        .onAppear { vm.load() }
    }
}
