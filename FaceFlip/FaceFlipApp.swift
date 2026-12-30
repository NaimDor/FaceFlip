import SwiftUI

@main
struct FaceFlipApp: App {
    var body: some Scene {
        WindowGroup {
            #if DEBUG
            DebugBoardView()
            #else
            Text(verbatim: "FaceFlip")
            #endif
        }
    }
}
