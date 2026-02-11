//
//  GameView.swift
//  TurnTimer
//
//  Created by Alex Ciprian lopez on 12/1/26.
//

import SwiftUI

struct GameView: View {
    
    @ObservedObject var viewModel: GameViewModel
    @StateObject private var speechManager = SpeechManager()

    private let colors: [Color] = [.red, .green, .purple, .yellow, .pink, .orange, .brown, .cyan]
    var body: some View {
        ZStack {
            getColorForPlayer(viewModel.currentPlayer)
                .ignoresSafeArea()
                .opacity(0.5)
            
            VStack(spacing: 24) {
                Text("Player \(viewModel.currentPlayer)")
                    .font(.largeTitle)
                    .bold()
                
                Text("\(viewModel.timeRemaining)")
                    .font(.system(size: 72, weight: .bold))
                
                Text("Say \"Stop\" to change player")
                    .font(.headline)
                    .opacity(0.8)
            }
            .foregroundColor(.white)
        }
        .toolbarColorScheme(.dark, for: .navigationBar)
        .task {
            speechManager.requestPermissions()
            try? speechManager.startListening {
                viewModel.nextPlayer()
            }
        }
        .onAppear {
            UIApplication.shared.isIdleTimerDisabled = true
        }
        .onDisappear {
            speechManager.stopListening()
            UIApplication.shared.isIdleTimerDisabled = false
        }
    }

    private func getColorForPlayer(_ player: Int) -> Color {
        colors[player % colors.count]
    }
}
