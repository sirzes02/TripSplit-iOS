import SwiftUI

extension Color {
    static let tripSplitBlue = Color(red: 0.14, green: 0.38, blue: 0.92)
    static let tripSplitTeal = Color(red: 0.08, green: 0.68, blue: 0.64)
}

struct TripSplitScreenBackground: View {
    var body: some View {
        LinearGradient(
            colors: [
                Color(uiColor: .systemGroupedBackground),
                Color.tripSplitBlue.opacity(0.06),
                Color(uiColor: .systemGroupedBackground),
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }
}

struct TripSplitCardModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(.background, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .strokeBorder(.primary.opacity(0.06), lineWidth: 1)
            }
            .shadow(color: .black.opacity(0.06), radius: 14, y: 6)
    }
}

extension View {
    func tripSplitCard() -> some View {
        modifier(TripSplitCardModifier())
    }
}

struct TripSplitIconBadge: View {
    let systemImage: String
    var tint: Color = .tripSplitBlue

    var body: some View {
        Image(systemName: systemImage)
            .font(.title3.weight(.semibold))
            .foregroundStyle(tint)
            .frame(width: 48, height: 48)
            .background(tint.opacity(0.12), in: RoundedRectangle(cornerRadius: 15, style: .continuous))
    }
}

struct TripSplitSectionHeader: View {
    let title: LocalizedStringResource
    let subtitle: LocalizedStringResource?

    init(_ title: LocalizedStringResource, subtitle: LocalizedStringResource? = nil) {
        self.title = title
        self.subtitle = subtitle
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title)
                .font(.title2.weight(.bold))

            if let subtitle {
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
