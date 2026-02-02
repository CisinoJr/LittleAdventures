//
//  GameView.swift
//  LittleAdventures
//
//  Created by Cisino Junior on 01/02/26.
//

import SwiftUI
import SpriteKit
import Combine

struct GameView: View {

	@StateObject private var gameState = GameState()
	@StateObject private var inputState = InputState()
	@State private var sceneID = UUID()

	var scene: GameScene {
		let scene = GameScene(size: UIScreen.main.bounds.size)
		scene.scaleMode = .resizeFill
		scene.gameState = gameState   // 🔗 inject state
		scene.inputState = inputState
		return scene
	}

	var body: some View {
		ZStack {
			SpriteView(scene: scene)
				.ignoresSafeArea()

			HUDView(gameState: gameState)

			VStack {
				Spacer()

				HStack {
					Spacer()

					JoystickView(direction: $inputState.rawDirection)
						.opacity(0.85)
						.scaleEffect(0.9)
						.shadow(radius: 8)
				}
				.frame(maxWidth: .infinity)   // 🔥 THIS IS THE KEY
				.padding(.bottom, 24)
			}

			// 🎁 Ending Screen
			if gameState.isFinished {
				EndingView {
					// 🔁 Play Again
					gameState.reset()
					sceneID = UUID() // forces SpriteKit scene recreation
				}
				.animation(.easeInOut(duration: 1.0), value: gameState.isFinished)
			}
		}
	}
}
