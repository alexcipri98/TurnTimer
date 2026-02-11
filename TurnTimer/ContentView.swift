//
//  ContentView.swift
//  TurnTimer
//
//  Created by Alex Ciprian lopez on 12/1/26.
//

import SwiftUI

import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = GameViewModel()
    
    var body: some View {
        NavigationStack {
            SetupView(viewModel: viewModel)
        }
    }
}
