//
//  PlayingState.swift
//  LittleAdventures
//
//  Created by Cisino Junior on 01/02/26.
//


import GameplayKit

final class PlayingState: GKState {
    unowned let scene: GameScene

    init(scene: GameScene) {
        self.scene = scene
    }
}
