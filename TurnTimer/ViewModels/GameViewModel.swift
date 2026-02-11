//
//  GameViewModel.swift
//  TurnTimer
//
//  Created by Alex Ciprian lopez on 12/1/26.
//

import AVFoundation
import Foundation
import SwiftUI

class GameViewModel: ObservableObject {
    
    // MARK: - Settings
    @Published var settings = GameSettings()
    
    // MARK: - Game State
    @Published var currentPlayer: Int = 1
    @Published var timeRemaining: Int = 0
    @Published var isGameActive: Bool = false
    
    private var timer: Timer?
    private var audioPlayer: AVAudioPlayer?

    // MARK: - Public API
    func startGame() {
        currentPlayer = 1
        timeRemaining = settings.roundTime
        isGameActive = true
        startTimer()
    }
    
    func nextPlayer() {
        currentPlayer = currentPlayer % settings.numberOfPlayers + 1
        timeRemaining = settings.roundTime
        startTimer()
    }

    func stopTimer() {
        timer?.invalidate()
    }
    
    // MARK: - Timer
    private func startTimer() {
        timer?.invalidate()
        
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            self.tick()
        }
    }
    
    private func tick() {
        if timeRemaining > 1 {
            timeRemaining -= 1
        } else {
            timeRemaining -= 1
            timer?.invalidate()

            let soundDuration = playEndSound()

            DispatchQueue.main.asyncAfter(deadline: .now() + soundDuration) {
                self.nextPlayer()
            }
        }
    }

    private func playEndSound() -> TimeInterval {
        guard let url = Bundle.main.url(forResource: "CounterFinished", withExtension: "wav") else {
            return 0
        }

        do {
            try AVAudioSession.sharedInstance().setActive(true)
            audioPlayer = try AVAudioPlayer(contentsOf: url)
            audioPlayer?.play()
            return audioPlayer?.duration ?? 0
        } catch {
            print("Error playing sound: \(error)")
            return 0
        }
    }
}
