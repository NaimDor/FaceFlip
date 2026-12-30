import Foundation
import Testing
import GameEngine

/// SplitMix64, so every test is repeatable.
struct SeededGenerator: RandomNumberGenerator {
    var state: UInt64

    init(seed: UInt64) { state = seed }

    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }
}

let boardID = UUID()
let people = (0..<24).map { _ in UUID() }

func makeGame(seed: UInt64 = 1) throws -> Game {
    var rng = SeededGenerator(seed: seed)
    return try Game(
        boardID: boardID, personIDs: people, firstName: "Noa", secondName: "Dan", using: &rng)
}

@Suite struct SetupTests {
    @Test func dealsEveryPersonToBothPlayers() throws {
        let game = try makeGame()
        #expect(game.boardID == boardID)
        #expect(game[.first].name == "Noa")
        #expect(game[.second].name == "Dan")
        #expect(game.winner == nil)
        for side in PlayerSide.allCases {
            #expect(game[side].cardOrder.count == people.count)
            #expect(Set(game[side].cardOrder) == Set(people))
            #expect(game[side].flippedIDs.isEmpty)
        }
    }

    @Test func shufflesCardsSeparatelyForEachPlayer() throws {
        let game = try makeGame()
        #expect(game[.first].cardOrder != game[.second].cardOrder)
        #expect(game[.first].cardOrder != people)
    }

    @Test func sameSeedGivesSameGame() throws {
        #expect(try makeGame(seed: 7) == makeGame(seed: 7))
    }

    @Test func secretsCoverTheBoardAndAreIndependent() throws {
        let games = try (0..<2000).map { try makeGame(seed: $0) }
        #expect(Set(games.map { $0[.first].secretPersonID }) == Set(people))
        #expect(Set(games.map { $0[.second].secretPersonID }) == Set(people))

        // Independent draws match about 1 time in 24, so about 83 in 2000.
        let matches = games.filter { $0[.first].secretPersonID == $0[.second].secretPersonID }.count
        #expect((40...130).contains(matches))
    }

    @Test func startingPlayerIsRandom() throws {
        let starts = try (0..<1000).filter { try makeGame(seed: $0).currentPlayer == .first }.count
        #expect((400...600).contains(starts))
    }

    @Test func rejectsUnusableBoards() {
        var rng = SeededGenerator(seed: 1)
        #expect(throws: GameError.notEnoughPeople) {
            try Game(
                boardID: boardID, personIDs: [people[0]], firstName: "", secondName: "", using: &rng)
        }
        #expect(throws: GameError.duplicatePeople) {
            try Game(
                boardID: boardID, personIDs: [people[0], people[0]], firstName: "", secondName: "",
                using: &rng)
        }
    }
}

@Suite struct TurnTests {
    @Test func flipAndRestore() throws {
        var game = try makeGame()
        let player = game.currentPlayer
        try game.toggleCard(people[3])
        try game.toggleCard(people[5])
        #expect(game[player].flippedIDs == [people[3], people[5]])
        try game.toggleCard(people[3])
        #expect(game[player].flippedIDs == [people[5]])
        #expect(game.currentPlayer == player)
    }

    @Test func playersFlipTheirOwnCardsAndTurnsAlternate() throws {
        var game = try makeGame()
        let starter = game.currentPlayer
        try game.toggleCard(people[0])
        try game.endTurn()
        #expect(game.currentPlayer == starter.opponent)
        try game.toggleCard(people[1])
        try game.endTurn()
        #expect(game.currentPlayer == starter)
        #expect(game[starter].flippedIDs == [people[0]])
        #expect(game[starter.opponent].flippedIDs == [people[1]])
    }

    @Test func rejectsPeopleNotOnTheBoard() throws {
        var game = try makeGame()
        let before = game
        #expect(throws: GameError.unknownPerson) { try game.toggleCard(UUID()) }
        #expect(throws: GameError.unknownPerson) { try game.guess(UUID()) }
        #expect(game == before)
    }
}

@Suite struct GuessTests {
    /// A game whose players hold different secrets, with `side` to move.
    func game(toMove side: PlayerSide) throws -> Game {
        let games = try (0..<100).map { try makeGame(seed: $0) }
        return try #require(
            games.first {
                $0.currentPlayer == side && $0[.first].secretPersonID != $0[.second].secretPersonID
            })
    }

    @Test(arguments: PlayerSide.allCases)
    func correctGuessWins(side: PlayerSide) throws {
        var game = try game(toMove: side)
        try game.guess(game[side.opponent].secretPersonID)
        #expect(game.winner == side)
        #expect(game.isOver)
    }

    @Test(arguments: PlayerSide.allCases)
    func wrongGuessLoses(side: PlayerSide) throws {
        var game = try game(toMove: side)
        // Guessing your own secret is wrong when the opponent holds another.
        try game.guess(game[side].secretPersonID)
        #expect(game.winner == side.opponent)
    }

    @Test func nothingChangesAfterTheGameEnds() throws {
        var game = try makeGame()
        try game.guess(people[0])
        let finished = game
        #expect(throws: GameError.gameOver) { try game.toggleCard(people[1]) }
        #expect(throws: GameError.gameOver) { try game.guess(people[1]) }
        #expect(throws: GameError.gameOver) { try game.endTurn() }
        #expect(game == finished)
    }
}

@Suite struct RematchTests {
    @Test func keepsBoardAndPlayersButStartsFresh() throws {
        var game = try makeGame()
        try game.toggleCard(people[0])
        try game.endTurn()
        try game.toggleCard(people[1])
        try game.guess(people[2])

        var rng = SeededGenerator(seed: 99)
        let next = game.rematch(using: &rng)
        #expect(next.boardID == game.boardID)
        #expect(next.winner == nil)
        for side in PlayerSide.allCases {
            #expect(next[side].name == game[side].name)
            #expect(next[side].flippedIDs.isEmpty)
            #expect(Set(next[side].cardOrder) == Set(people))
            #expect(next[side].cardOrder != game[side].cardOrder)
        }
    }

    @Test func drawsNewSecrets() throws {
        let game = try makeGame()
        var rng = SeededGenerator(seed: 5)
        let secrets = (0..<1000).map { _ in game.rematch(using: &rng)[.first].secretPersonID }
        #expect(Set(secrets) == Set(people))
    }
}

@Suite struct SavingTests {
    @Test func gameInProgressSurvivesEncoding() throws {
        var game = try makeGame()
        try game.toggleCard(people[4])
        try game.endTurn()
        try game.toggleCard(people[8])

        var restored = try JSONDecoder().decode(Game.self, from: JSONEncoder().encode(game))
        #expect(restored == game)

        let mover = restored.currentPlayer
        try restored.guess(restored[mover.opponent].secretPersonID)
        #expect(restored.winner == mover)
        let finished = try JSONDecoder().decode(Game.self, from: JSONEncoder().encode(restored))
        #expect(finished == restored)
    }
}
