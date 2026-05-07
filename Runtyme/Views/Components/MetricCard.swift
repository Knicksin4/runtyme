import SwiftUI

// MARK: - Active Run card (large, full-bleed, scales to fit any pace/time value)

struct RunMetricCard: View {
    let title: String
    let value: String
    var unit: String? = nil
    /// Maximum font size. Text scales down to `maxFontSize * minimumScaleFactor` before clipping.
    var maxFontSize: CGFloat = 44
    var minimumScaleFactor: CGFloat = 0.32

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title)
                .font(.system(size: 9, weight: .semibold, design: .rounded))
                .foregroundColor(.secondary)
                .textCase(.uppercase)
                .tracking(1.4)
                .lineLimit(1)

            HStack(alignment: .lastTextBaseline, spacing: 3) {
                Text(value)
                    .font(.system(size: maxFontSize, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(minimumScaleFactor)
                    .monospacedDigit()
                    // Give value higher layout priority so unit label keeps its fixed size
                    .layoutPriority(1)

                if let unit {
                    Text(unit)
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                        // Prevent unit from being compressed or broken across lines
                        .fixedSize(horizontal: true, vertical: false)
                }
            }
            // Constrain the HStack so minimumScaleFactor actually triggers
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity, minHeight: 86, alignment: .topLeading)
        .background(Color(.systemGray6))
        .cornerRadius(20)
    }
}

// MARK: - Duration display (full-width, centered, scales for h:mm:ss)

struct DurationDisplay: View {
    let value: String
    /// Starting font size — scales down to 50% before it touches the edges
    var maxFontSize: CGFloat = 72

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: maxFontSize, weight: .black, design: .rounded))
                .foregroundColor(.white)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.45)
                .frame(maxWidth: .infinity, alignment: .center)

            Text("Duration")
                .font(.system(size: 9, weight: .semibold, design: .rounded))
                .foregroundColor(.secondary)
                .textCase(.uppercase)
                .tracking(1.5)
        }
    }
}

// MARK: - Summary / detail / profile card (smaller, left-aligned, also scales)

struct MetricCard: View {
    let title: String
    let value: String
    let subtitle: String
    var accent: Color = .green

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.system(size: 9, weight: .semibold))
                .foregroundColor(.secondary)
                .textCase(.uppercase)
                .tracking(1.2)
                .lineLimit(1)

            Text(value)
                .font(.system(size: 26, weight: .bold, design: .rounded))
                .foregroundColor(.primary)
                .lineLimit(1)
                .minimumScaleFactor(0.4)
                .monospacedDigit()
                .frame(maxWidth: .infinity, alignment: .leading)

            Text(subtitle)
                .font(.caption)
                .foregroundColor(accent)
                .lineLimit(1)
        }
        .padding(16)
        .frame(maxWidth: .infinity, minHeight: 80, alignment: .topLeading)
        .background(Color(.systemGray6))
        .cornerRadius(16)
    }
}

// MARK: - Deprecated shim so other callers keep compiling while we migrate

@available(*, deprecated, renamed: "RunMetricCard")
struct LargeMetricCard: View {
    let title: String
    let value: String
    let unit: String

    var body: some View {
        RunMetricCard(title: title, value: value, unit: unit)
    }
}
