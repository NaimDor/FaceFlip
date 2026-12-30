import Foundation

public enum PlayerSide: String, Codable, CaseIterable, Sendable {
    case first
    case second

    public var opponent: PlayerSide {
        self == .first ? .second : .first
    }
}

public struct PlayerState: Codable, Equatable, Sendable {
    public let name: String
    /// The person this player holds, which the opponent is trying to guess.
    public let secretPersonID: UUID
    /// Every person on the board, in the order this player sees them.
    public let cardOrder: [UUID]
    public internal(set) var flippedIDs: Set<UUID> = []
}

public enum GameError: Error, Equatable {
    case notEnoughPeople
    case duplicatePeople
    case unknownPerson
    case gameOver
}

/// The rules of one pass-and-play game.
///
/// Every action applies to `currentPlayer`. The whole value is `Codable`, so
/// encoding it after each action is enough to restore an interrupted game.
public struct Game: Codable, Equatable, Sendable {
    public let boardID: UUID
    public private(set) var currentPlayer: PlayerSide
    public private(set) var winner: PlayerSide?

    private var first: PlayerState
    private var second: PlayerState

    public init(
        boardID: UUID,
        personIDs: [UUID],
        firstName: String,
        secondName: String,
        using rng: inout some RandomNumberGenerator
    ) throws(GameError) {
        guard personIDs.count >= 2 else { throw .notEnoughPeople }
        guard Set(personIDs).count == personIDs.count else { throw .duplicatePeople }
        self.init(
            boardID: boardID,
            validPersonIDs: personIDs,
            firstName: firstName,
            secondName: secondName,
            using: &rng
        )
    }

    /// `validPersonIDs` must be non-empty and free of duplicates.
    private init(
        boardID: UUID,
        validPersonIDs ids: [UUID],
        firstName: String,
        secondName: String,
        using rng: inout some RandomNumberGenerator
    ) {
        self.boardID = boardID
        first = Self.deal(to: firstName, from: ids, using: &rng)
        second = Self.deal(to: secondName, from: ids, using: &rng)
        currentPlayer = Bool.random(using: &rng) ? .first : .second
    }

    private static func deal(
        to name: String,
        from ids: [UUID],
        using rng: inout some RandomNumberGenerator
    ) -> PlayerState {
        PlayerState(
            name: name,
            secretPersonID: ids.randomElement(using: &rng)!,
            cardOrder: ids.shuffled(using: &rng)
        )
    }

    public subscript(side: PlayerSide) -> PlayerState {
        side == .first ? first : second
    }

    public var isOver: Bool { winner != nil }

    /// Flips a card down on the current player's board, or restores it.
    public mutating func toggleCard(_ personID: UUID) throws(GameError) {
        try checkCanAct(on: personID)
        switch currentPlayer {
        case .first: first.flippedIDs.formSymmetricDifference([personID])
        case .second: second.flippedIDs.formSymmetricDifference([personID])
        }
    }

    public mutating func endTurn() throws(GameError) {
        guard !isOver else { throw .gameOver }
        currentPlayer = currentPlayer.opponent
    }

    /// Makes the current player's final guess. A wrong guess loses the game.
    public mutating func guess(_ personID: UUID) throws(GameError) {
        try checkCanAct(on: personID)
        let isCorrect = self[currentPlayer.opponent].secretPersonID == personID
        winner = isCorrect ? currentPlayer : currentPlayer.opponent
    }

    /// A fresh game with the same board and players. Secrets, card orders and
    /// the starting player are all drawn again.
    public func rematch(using rng: inout some RandomNumberGenerator) -> Game {
        Game(
            boardID: boardID,
            validPersonIDs: first.cardOrder,
            firstName: first.name,
            secondName: second.name,
            using: &rng
        )
    }

    private func checkCanAct(on personID: UUID) throws(GameError) {
        guard !isOver else { throw .gameOver }
        guard first.cardOrder.contains(personID) else { throw .unknownPerson }
    }
}
