import SwiftUI

struct CTAButton: View {
    let title: String
    var icon: String? = nil
    var style: CTAStyle = .primary
    let action: () -> Void

    enum CTAStyle {
        case primary, secondary, destructive

        var background: Color {
            switch self {
            case .primary: return .green
            case .secondary: return Color(.systemGray5)
            case .destructive: return .red
            }
        }

        var foreground: Color {
            switch self {
            case .primary: return .black
            case .secondary: return .primary
            case .destructive: return .white
            }
        }
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let icon = icon {
                    Image(systemName: icon)
                        .font(.headline)
                }
                Text(title)
                    .font(.headline)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(style.background)
            .foregroundColor(style.foreground)
            .cornerRadius(16)
        }
    }
}
