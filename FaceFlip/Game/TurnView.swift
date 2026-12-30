import GameEngine
import SwiftUI

struct TurnView: View {
    let session: GameSession
    let game: Game

    @State private var isGuessing = false
    @State private var pendingGuess: PlayBoard.Card?
    /// Resets by itself when the finger lifts or the system cancels the touch.
    @GestureState private var isPeeking = false
    @Environment(\.scenePhase) private var scenePhase

    private var player: PlayerState { game[game.currentPlayer] }

    var body: some View {
        VStack(spacing: 8) {
            header
            CardGrid(cards: player.cardOrder.compactMap(session.board.card)) { card, side in
                let isFlipped = player.flippedIDs.contains(card.id)
                Button { tap(card) } label: {
                    CardView(card: card, side: side, isFlipped: isFlipped)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Text(verbatim: card.label))
                .accessibilityValue(isFlipped ? Text("Down") : Text("Up"))
            }
            .overlay { if isPeeking { secretCard } }
            controls
        }
        .padding(.horizontal, 12)
        .padding(.bottom, 8)
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .sensoryFeedback(.impact(weight: .light), trigger: player.flippedIDs)
        .alert(
            "Guess \(pendingGuess?.label ?? "")?",
            isPresented: Binding(
                get: { pendingGuess != nil },
                set: { if !$0 { pendingGuess = nil } }
            ),
            presenting: pendingGuess
        ) { card in
            Button("Guess") { session.guess(card.id) }
            Button("Cancel", role: .cancel) {}
        } message: { _ in
            Text("If you're wrong, you lose the game.")
        }
        .onChange(of: scenePhase) { _, phase in
            // An alert would sit above the app switcher shield.
            if phase != .active { pendingGuess = nil }
        }
    }

    private var header: some View {
        Group {
            if isGuessing {
                Text("Tap the person you want to guess")
            } else {
                Text("\(player.name)'s turn")
            }
        }
        .font(.headline)
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .frame(height: 28)
    }

    private var controls: some View {
        HStack(spacing: 8) {
            if isGuessing {
                Button { isGuessing = false } label: { WideLabel("Cancel") }
                    .buttonStyle(.bordered)
            } else {
                peekButton
                Button { isGuessing = true } label: { WideLabel("Guess") }
                    .buttonStyle(.bordered)
                Button { session.endTurn() } label: { WideLabel("End turn") }
                    .buttonStyle(.borderedProminent)
            }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .controlSize(.large)
    }

    private var peekButton: some View {
        Label("Hold to peek", systemImage: "eye")
            .labelStyle(.iconOnly)
            .font(.title3)
            .foregroundStyle(.tint)
            .frame(width: 60, height: 50)
            .background(.tint.opacity(isPeeking ? 0.35 : 0.15), in: .rect(cornerRadius: 12))
            .contentShape(.rect)
            .gesture(
                LongPressGesture(minimumDuration: 0.2)
                    .sequenced(before: DragGesture(minimumDistance: 0))
                    .updating($isPeeking) { value, isPeeking, _ in
                        if case .second = value { isPeeking = true }
                    }
            )
            .accessibilityAddTraits(.isButton)
            .accessibilityHint(Text("Shows your secret person while you hold."))
    }

    @ViewBuilder private var secretCard: some View {
        if let card = session.board.card(player.secretPersonID) {
            VStack(spacing: 12) {
                Text("Your secret person")
                    .font(.headline)
                    .foregroundStyle(.secondary)
                Image(uiImage: card.image)
                    .resizable()
                    .scaledToFit()
                    .clipShape(.rect(cornerRadius: 16))
                    .frame(maxWidth: 220)
                Text(verbatim: card.label)
                    .font(.title.bold())
            }
            .padding(24)
            .background(.background, in: .rect(cornerRadius: 24))
            .shadow(radius: 20)
            .accessibilityElement(children: .combine)
        }
    }

    private func tap(_ card: PlayBoard.Card) {
        if isGuessing {
            pendingGuess = card
        } else {
            session.toggleCard(card.id)
        }
    }
}
