import GameEngine
import SwiftUI

struct ResultView: View {
    let session: GameSession
    let game: Game

    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            if let winner = game.winner {
                VStack(spacing: 8) {
                    Text("\(game[winner].name) wins!")
                        .font(.largeTitle.bold())
                    // The player who guessed is still the current player.
                    if winner == game.currentPlayer {
                        Text("\(game[game.currentPlayer].name) guessed right.")
                    } else {
                        Text("\(game[game.currentPlayer].name) guessed wrong.")
                    }
                }
                .multilineTextAlignment(.center)
            }
            HStack(alignment: .top, spacing: 16) {
                ForEach(PlayerSide.allCases, id: \.self) { side in
                    secret(of: game[side])
                }
            }
            Spacer()
            Button { session.rematch() } label: { WideLabel("Rematch") }
                .buttonStyle(.borderedProminent)
            Button { session.goHome() } label: { WideLabel("Home") }
                .buttonStyle(.bordered)
        }
        .controlSize(.large)
        .padding(24)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    @ViewBuilder private func secret(of player: PlayerState) -> some View {
        if let card = session.board.card(player.secretPersonID) {
            VStack(spacing: 8) {
                Text("\(player.name) had")
                    .foregroundStyle(.secondary)
                Image(uiImage: card.image)
                    .resizable()
                    .scaledToFit()
                    .clipShape(.rect(cornerRadius: 16))
                    .frame(maxWidth: 160)
                Text(verbatim: card.label)
                    .font(.headline)
            }
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
            .accessibilityElement(children: .combine)
        }
    }
}
