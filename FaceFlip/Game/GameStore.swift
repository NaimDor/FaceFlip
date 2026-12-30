import Foundation
import GameEngine
import OSLog

/// Keeps the current game in one file, so it survives the app closing.
struct GameStore {
    var url = URL.applicationSupportDirectory.appending(path: "current-game.json")

    private static let logger = Logger(subsystem: "FaceFlip", category: "GameStore")

    func load() -> Game? {
        guard let data = try? Data(contentsOf: url) else { return nil }
        do {
            return try JSONDecoder().decode(Game.self, from: data)
        } catch {
            Self.logger.error("Could not read the saved game: \(error)")
            return nil
        }
    }

    func save(_ game: Game) {
        do {
            try FileManager.default.createDirectory(
                at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            try JSONEncoder().encode(game).write(to: url, options: [.atomic, .completeFileProtection])
        } catch {
            Self.logger.error("Could not save the game: \(error)")
        }
    }

    func clear() {
        try? FileManager.default.removeItem(at: url)
    }
}
