import SwiftUI

/// Lays out a board four cards wide, sized so every card fits without scrolling.
struct CardGrid<Cell: View>: View {
    let cards: [PlayBoard.Card]
    /// Builds a card for the given photo side length.
    @ViewBuilder let cell: (PlayBoard.Card, CGFloat) -> Cell

    private let columns = 4
    private let spacing: CGFloat = 8

    var body: some View {
        GeometryReader { proxy in
            let rows = max(1, (cards.count + columns - 1) / columns)
            let cellWidth = (proxy.size.width - spacing * CGFloat(columns - 1)) / CGFloat(columns)
            let cellHeight = (proxy.size.height - spacing * CGFloat(rows - 1)) / CGFloat(rows)
            let side = max(0, min(cellWidth, cellHeight - CardView.labelHeight))

            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(), spacing: spacing), count: columns),
                spacing: spacing
            ) {
                ForEach(cards) { cell($0, side) }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
    }
}

struct CardView: View {
    static let labelHeight: CGFloat = 18

    let card: PlayBoard.Card
    let side: CGFloat
    let isFlipped: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: 0) {
            FlippingPhoto(angle: isFlipped ? 180 : 0, image: card.image, side: side)
                .animation(reduceMotion ? nil : .easeInOut(duration: 0.35), value: isFlipped)
            Text(verbatim: card.label)
                .font(.system(size: 13, weight: .medium))
                .strikethrough(isFlipped)
                .foregroundStyle(isFlipped ? .secondary : .primary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(height: Self.labelHeight)
        }
        .contentShape(.rect)
    }
}

/// Swaps the photo for the card back halfway through the turn.
private struct FlippingPhoto: View, Animatable {
    var angle: Double
    let image: UIImage
    let side: CGFloat

    nonisolated var animatableData: Double {
        get { angle }
        set { angle = newValue }
    }

    var body: some View {
        ZStack {
            if angle < 90 {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                Color(.secondarySystemFill)
                Image(systemName: "xmark")
                    .font(.system(size: side * 0.4, weight: .semibold))
                    .foregroundStyle(.secondary)
            }
        }
        .frame(width: side, height: side)
        .clipShape(.rect(cornerRadius: 10))
        .rotation3DEffect(.degrees(angle), axis: (x: 0, y: 1, z: 0), perspective: 0.4)
    }
}
