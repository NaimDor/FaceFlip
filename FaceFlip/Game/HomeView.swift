import SwiftUI

struct HomeView: View {
    let session: GameSession

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                Spacer()
                Text(verbatim: "FaceFlip")
                    .font(.largeTitle.bold())
                Text("Find out who the other player is hiding.")
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                Spacer()
                if session.game != nil {
                    Button { session.resume() } label: { WideLabel("Continue game") }
                        .buttonStyle(.borderedProminent)
                    NavigationLink { SetupView(session: session) } label: { WideLabel("New game") }
                        .buttonStyle(.bordered)
                } else {
                    NavigationLink { SetupView(session: session) } label: { WideLabel("Play") }
                        .buttonStyle(.borderedProminent)
                }
            }
            .controlSize(.large)
            .padding(24)
        }
    }
}

/// Button text that fills the width of the screen.
struct WideLabel: View {
    private let title: LocalizedStringKey

    init(_ title: LocalizedStringKey) { self.title = title }

    var body: some View {
        Text(title).frame(maxWidth: .infinity)
    }
}

private struct SetupView: View {
    let session: GameSession
    @AppStorage("firstPlayerName") private var firstName = ""
    @AppStorage("secondPlayerName") private var secondName = ""

    var body: some View {
        Form {
            Section {
                TextField("Player 1", text: $firstName)
                TextField("Player 2", text: $secondName)
            } header: {
                Text("Who is playing?")
            } footer: {
                Text("The app picks who goes first.")
            }
            .textContentType(.givenName)
            .autocorrectionDisabled()
        }
        .navigationTitle("New game")
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            Button(action: start) { WideLabel("Start") }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .padding(24)
        }
    }

    private func start() {
        session.start(
            firstName: name(firstName, default: String(localized: "Player 1")),
            secondName: name(secondName, default: String(localized: "Player 2"))
        )
    }

    private func name(_ text: String, default fallback: String) -> String {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? fallback : trimmed
    }
}
