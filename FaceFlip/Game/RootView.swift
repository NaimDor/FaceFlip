import SwiftUI

struct RootView: View {
    let session: GameSession
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        ZStack {
            if session.isPlaying, let game = session.game {
                if game.isOver {
                    ResultView(session: session, game: game)
                } else if session.isCovered {
                    HandoffView(session: session, name: game[game.currentPlayer].name)
                } else {
                    TurnView(session: session, game: game)
                }
                if scenePhase != .active {
                    ShieldView()
                }
            } else {
                HomeView(session: session)
            }
        }
        .onChange(of: scenePhase) { _, phase in
            // Whoever reopens the app may not be the player whose turn it is.
            if phase == .background { session.cover() }
        }
    }
}

/// Hides the game in the app switcher.
private struct ShieldView: View {
    var body: some View {
        ZStack {
            Color(.systemBackground)
            Image(systemName: "eye.slash")
                .font(.system(size: 56))
                .foregroundStyle(.secondary)
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}
