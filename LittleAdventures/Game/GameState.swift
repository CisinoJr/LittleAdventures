//
//  GameState.swift
//  LittleAdventures
//
//  Created by Cisino Junior on 01/02/26.
//

import Foundation
import Combine

final class GameState: ObservableObject {
	@Published var heartsCollected: Int = 0

	let heartsToFinish: Int = 10

	var isFinished: Bool {
		heartsCollected >= heartsToFinish
	}

	func reset() {
		heartsCollected = 0
	}
}
