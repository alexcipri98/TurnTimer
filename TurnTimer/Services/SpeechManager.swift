//
//  SpeechManager.swift
//  TurnTimer
//
//  Created by Alex Ciprian lopez on 12/1/26.
//

import Foundation
import Speech
import AVFoundation
import Observation

class SpeechManager: ObservableObject {
    
    private let recognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
    private let audioEngine = AVAudioEngine()
    
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var task: SFSpeechRecognitionTask?
    
    @Published var lastRecognizedText: String = ""
    
    // Cooldown para evitar múltiples "Stop"
    private var lastTriggerDate: Date?
    private let cooldown: TimeInterval = 2.0
    
    // MARK: - Permissions
    func requestPermissions() {
        SFSpeechRecognizer.requestAuthorization { _ in }
        AVAudioSession.sharedInstance().requestRecordPermission { _ in }
    }
    
    // MARK: - Start Listening
    func startListening(onStopDetected: @escaping () -> Void) throws {
        
        stopListening()
        
        let audioSession = AVAudioSession.sharedInstance()
        try audioSession.setCategory(
            .playAndRecord,
            mode: .spokenAudio,
            options: [
                .defaultToSpeaker,
                .duckOthers,
                .allowBluetoothHFP
            ]
        )
        try audioSession.setActive(true, options: .notifyOthersOnDeactivation)
        
        request = SFSpeechAudioBufferRecognitionRequest()
        guard let request else { return }
        
        request.shouldReportPartialResults = true
        
        let inputNode = audioEngine.inputNode
        
        task = recognizer?.recognitionTask(with: request) { result, error in
            guard let result else { return }
            
            let text = result.bestTranscription.formattedString.lowercased()
            self.lastRecognizedText = text
            
            if self.detectStop(in: text) {
                onStopDetected()
            }
        }
        
        let format = inputNode.outputFormat(forBus: 0)
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: format) {
            buffer, _ in
            self.request?.append(buffer)
        }
        
        audioEngine.prepare()
        try audioEngine.start()
    }
    
    // MARK: - Stop Listening
    func stopListening() {
        audioEngine.stop()
        audioEngine.inputNode.removeTap(onBus: 0)
        request?.endAudio()
        task?.cancel()
        
        request = nil
        task = nil
    }
    
    // MARK: - Detection Logic
    private func detectStop(in text: String) -> Bool {
        guard text.contains("stop") else { return false }
        
        let now = Date()
        if let last = lastTriggerDate,
           now.timeIntervalSince(last) < cooldown {
            return false
        }
        
        lastTriggerDate = now
        return true
    }
}
