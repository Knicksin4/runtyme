import SwiftUI

struct LeaderboardView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var vm = LeaderboardViewModel()

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()

                if vm.isLoading {
                    ProgressView()
                        .tint(.green)
                } else if vm.entries.isEmpty {
                    Text("No entries yet")
                        .foregroundColor(.secondary)
                } else {
                    ScrollView {
                        VStack(spacing: 0) {
                            // Header
                            HStack {
                                Text("This Week's Leaders")
                                    .font(.headline)
                                    .foregroundColor(.secondary)
                                Spacer()
                                Text("Distance")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            .padding(.horizontal, 20)
                            .padding(.vertical, 12)

                            ForEach(Array(vm.entries.enumerated()), id: \.element.id) { index, entry in
                                LeaderboardRow(rank: index + 1, entry: entry, unit: appState.unitPreference)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 4)
                            }
                        }
                        .padding(.top, 8)
                    }
                }
            }
            .navigationTitle("Leaderboard")
            .navigationBarTitleDisplayMode(.large)
            .onAppear { vm.load() }
            .refreshable { vm.load() }
        }
    }
}

struct LeaderboardRow: View {
    let rank: Int
    let entry: LeaderboardEntry
    let unit: UnitPreference

    var body: some View {
        HStack(spacing: 16) {
            // Rank badge
            ZStack {
                Circle()
                    .fill(rankColor.opacity(0.2))
                    .frame(width: 40, height: 40)
                if rank <= 3 {
                    Text(rankEmoji)
                        .font(.title3)
                } else {
                    Text("\(rank)")
                        .font(.headline)
                        .foregroundColor(rankColor)
                }
            }

            // Avatar + name
            ZStack {
                Circle()
                    .fill(entry.isCurrentUser ? Color.green.opacity(0.2) : Color(.systemGray5))
                    .frame(width: 40, height: 40)
                Text(String(entry.username.prefix(1)))
                    .font(.subheadline.bold())
                    .foregroundColor(entry.isCurrentUser ? .green : .primary)
            }

            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(entry.username)
                        .font(.subheadline.bold())
                    if entry.isCurrentUser {
                        Text("You")
                            .font(.caption)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.green.opacity(0.2))
                            .foregroundColor(.green)
                            .cornerRadius(6)
                    }
                }
            }

            Spacer()

            Text(entry.formattedDistance(unit: unit))
                .font(.subheadline.monospacedDigit())
                .foregroundColor(entry.isCurrentUser ? .green : .primary)
        }
        .padding(14)
        .background(entry.isCurrentUser ? Color.green.opacity(0.08) : Color(.systemGray6))
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(entry.isCurrentUser ? Color.green.opacity(0.4) : Color.clear, lineWidth: 1)
        )
    }

    private var rankColor: Color {
        switch rank {
        case 1: return .yellow
        case 2: return Color(white: 0.75)
        case 3: return Color(red: 0.8, green: 0.5, blue: 0.2)
        default: return .secondary
        }
    }

    private var rankEmoji: String {
        switch rank {
        case 1: return "🥇"
        case 2: return "🥈"
        case 3: return "🥉"
        default: return "\(rank)"
        }
    }
}
