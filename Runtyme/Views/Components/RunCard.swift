import SwiftUI

struct RunCard: View {
    let run: Run
    let unit: UnitPreference

    private var dateString: String {
        let f = DateFormatter()
        f.dateStyle = .medium
        f.timeStyle = .short
        return f.string(from: run.startTime)
    }

    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(Color.green.opacity(0.15))
                    .frame(width: 48, height: 48)
                Image(systemName: "figure.run")
                    .foregroundColor(.green)
                    .font(.title3)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(dateString)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                HStack(spacing: 12) {
                    Label(run.formattedDistance(unit: unit), systemImage: "")
                        .font(.headline)
                        .labelStyle(.titleOnly)
                    Text("·")
                        .foregroundColor(.secondary)
                    Text(run.formattedDuration())
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text(run.formattedPace(unit: unit))
                    .font(.caption)
                    .foregroundColor(.secondary)
                Image(systemName: "chevron.right")
                    .foregroundColor(.secondary)
                    .font(.caption)
            }
        }
        .padding(16)
        .background(Color(.systemGray6))
        .cornerRadius(16)
    }
}
