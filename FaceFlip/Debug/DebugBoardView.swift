#if DEBUG
import GameEngine
import SwiftUI

/// Shows the debug board in the 4 x 6 layout the game will use.
struct DebugBoardView: View {
    private struct Card: Identifiable {
        let id: UUID
        let label: String
        let image: UIImage
    }

    @State private var cards: [Card] = {
        let people = DebugBoard.people
        let labels = cardLabels(for: people.map(\.displayName))
        return zip(people, labels).map { person, label in
            Card(id: person.id, label: label, image: UIImage(data: person.imageData) ?? UIImage())
        }
    }()

    private let columns = 4
    private let spacing: CGFloat = 8
    private let labelHeight: CGFloat = 18

    var body: some View {
        GeometryReader { proxy in
            let rows = (cards.count + columns - 1) / columns
            let cellWidth = (proxy.size.width - spacing * CGFloat(columns - 1)) / CGFloat(columns)
            let cellHeight = (proxy.size.height - spacing * CGFloat(rows - 1)) / CGFloat(rows)
            let side = max(0, min(cellWidth, cellHeight - labelHeight))

            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(), spacing: spacing), count: columns),
                spacing: spacing
            ) {
                ForEach(cards) { card in
                    VStack(spacing: 0) {
                        Image(uiImage: card.image)
                            .resizable()
                            .frame(width: side, height: side)
                            .clipShape(.rect(cornerRadius: 10))
                        Text(verbatim: card.label)
                            .font(.system(size: 13, weight: .medium))
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                            .frame(height: labelHeight)
                    }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(Text(verbatim: card.label))
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .padding(12)
    }
}

#Preview {
    DebugBoardView()
}
#endif
