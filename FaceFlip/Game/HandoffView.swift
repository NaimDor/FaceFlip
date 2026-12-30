import SwiftUI

/// Shown between turns. The button sits away from End turn, so a double tap
/// there cannot reveal the next player's board.
struct HandoffView: View {
    let session: GameSession
    let name: String

    var body: some View {
        VStack(spacing: 32) {
            Spacer()
            Image(systemName: "iphone.gen3")
                .font(.system(size: 64))
                .foregroundStyle(.tint)
                .accessibilityHidden(true)
            Text("Pass the phone to \(name)")
                .font(.title.bold())
                .multilineTextAlignment(.center)
            Button { session.reveal() } label: {
                WideLabel("I'm \(name)")
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            Spacer()
            Spacer()
        }
        .padding(24)
        .overlay(alignment: .topLeading) {
            Button { session.goHome() } label: {
                Label("Home", systemImage: "house")
            }
            .padding()
        }
    }
}
