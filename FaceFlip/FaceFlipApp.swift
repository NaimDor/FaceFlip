import SwiftUI

@main
struct FaceFlipApp: App {
    #if DEBUG || TESTFLIGHT
    @State private var session = GameSession(board: DebugBoard.board, store: GameStore())
    #endif

    var body: some Scene {
        WindowGroup {
            #if DEBUG || TESTFLIGHT
            RootView(session: session)
            #else
            Text(verbatim: "FaceFlip")
            #endif
        }
    }
}
