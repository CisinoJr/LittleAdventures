//
//  HUDView.swift
//  LittleAdventures
//
//  Created by Cisino Junior on 01/02/26.
//


import SwiftUI

struct HUDView: View {

    @ObservedObject var gameState: GameState

    var body: some View {
        HStack {
            Label(
                "\(gameState.heartsCollected)",
                systemImage: "heart.fill"
            )
            .font(.title2)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(.ultraThinMaterial)
            .clipShape(Capsule())

            Spacer()
        }
        .padding()
        .foregroundColor(.pink)
    }
}
