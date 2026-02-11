import SwiftUI

struct SetupView: View {
    
    @ObservedObject var viewModel: GameViewModel
    
    var body: some View {
        VStack(spacing: 32) {
            
            // MARK: - Title
            VStack(spacing: 8) {
                Text("TurnTimer")
                    .font(.system(size: 40, weight: .bold))
                
                Text("Just say “Next”")
                    .font(.headline)
                    .foregroundColor(.secondary)
            }
            
            // MARK: - Players
            settingCard {
                VStack(spacing: 12) {
                    Text("Players")
                        .font(.headline)
                        .foregroundColor(.secondary)
                    
                    Text("\(viewModel.settings.numberOfPlayers)")
                        .font(.system(size: 56, weight: .bold))
                    
                    Stepper(
                        "",
                        value: $viewModel.settings.numberOfPlayers,
                        in: 2...50
                    )
                }
            }
            
            // MARK: - Time
            settingCard {
                VStack(spacing: 12) {
                    Text("Time per round")
                        .font(.headline)
                        .foregroundColor(.secondary)
                    
                    Text("\(viewModel.settings.roundTime)s")
                        .font(.system(size: 48, weight: .bold))
                    
                    Stepper(
                        "",
                        value: $viewModel.settings.roundTime,
                        in: 5...300,
                        step: 5
                    )
                }
            }
            
            Spacer()
            
            // MARK: - Start Button
            Button {
                viewModel.startGame()
            } label: {
                Text("Start Game")
                    .font(.system(size: 22, weight: .bold))
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(
                        LinearGradient(
                            colors: [.blue, .purple],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .foregroundColor(.white)
                    .cornerRadius(16)
                    .shadow(radius: 8)
            }
        }
        .padding()
        .navigationDestination(isPresented: $viewModel.isGameActive) {
            GameView(viewModel: viewModel)
        }
        .onAppear {
            viewModel.stopTimer()
        }
    }
    
    // MARK: - Card Style
    private func settingCard<Content: View>(
        @ViewBuilder content: () -> Content
    ) -> some View {
        content()
            .frame(maxWidth: .infinity)
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color(.secondarySystemBackground))
            )
    }
}
