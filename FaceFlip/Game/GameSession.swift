import Foundation
import GameEngine
import Observation

/// Connects the rules to the screens: which screen is showing, and saving
/// the game after every action.
@MainActor @Observable
final class GameSession {
    let board: PlayBoard
    private(set) var game: Game?
    /// False while the home screen is showing, even if a game is in progress.
    private(set) var isPlaying = false
    /// True while the "Pass the phone" screen hides the board.
    private(set) var isCovered = true

    @ObservationIgnored private let store: GameStore

    init(board: PlayBoard, store: GameStore) {
        self.board = board
        self.store = store
        if let saved = store.load(), saved.boardID == board.id,
            Set(saved[.first].cardOrder) == Set(board.cards.map(\.id))
        {
            game = saved
            isPlaying = true
        }
    }

    func start(firstName: String, secondName: String) {
        var rng = SystemRandomNumberGenerator()
        do {
            begin(try Game(
                boardID: board.id,
                personIDs: board.cards.map(\.id),
                firstName: firstName,
                secondName: secondName,
                using: &rng
            ))
        } catch {
            assertionFailure("Unplayable board: \(error)")
        }
    }

    func rematch() {
        guard let game else { return }
        var rng = SystemRandomNumberGenerator()
        begin(game.rematch(using: &rng))
    }

    private func begin(_ newGame: Game) {
        isCovered = true
        game = newGame
        isPlaying = true
        store.save(newGame)
    }

    /// Hides the board until the current player says they have the phone.
    func cover() { isCovered = true }

    func reveal() { isCovered = false }

    func toggleCard(_ id: UUID) {
        act { try $0.toggleCard(id) }
    }

    func guess(_ id: UUID) {
        act { try $0.guess(id) }
    }

    func endTurn() {
        act { try $0.endTurn() }
        isCovered = true
    }

    /// Ignores actions while the cover is up. A quick second tap can arrive
    /// before the screen updates, and would otherwise end the next turn too.
    private func act(_ action: (inout Game) throws -> Void) {
        guard !isCovered, var next = game, !next.isOver else { return }
        do {
            try action(&next)
            game = next
            store.save(next)
        } catch {
            assertionFailure("Rejected action: \(error)")
        }
    }

    func goHome() {
        isCovered = true
        isPlaying = false
        if game?.isOver == true {
            game = nil
            store.clear()
        }
    }

    func resume() { isPlaying = game != nil }
}
