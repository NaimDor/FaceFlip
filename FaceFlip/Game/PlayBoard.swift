import GameEngine
import UIKit

/// A board ready to play, with decoded photos and card labels.
struct PlayBoard {
    struct Card: Identifiable {
        let id: UUID
        let label: String
        let image: UIImage
    }

    let id: UUID
    let cards: [Card]
    private let cardsByID: [UUID: Card]

    init(id: UUID, people: [(id: UUID, displayName: String, imageData: Data)]) {
        self.id = id
        cards = zip(people, cardLabels(for: people.map(\.displayName))).map { person, label in
            Card(id: person.id, label: label, image: UIImage(data: person.imageData) ?? UIImage())
        }
        cardsByID = Dictionary(uniqueKeysWithValues: cards.map { ($0.id, $0) })
    }

    func card(_ id: UUID) -> Card? { cardsByID[id] }
}
