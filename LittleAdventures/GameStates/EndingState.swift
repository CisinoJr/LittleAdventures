//
//  EndingState.swift
//  LittleAdventures
//
//  Created by Cisino Junior on 01/02/26.
//


import GameplayKit

final class EndingState: GKState {
    unowned let scene: GameScene

    init(scene: GameScene) {
        self.scene = scene
    }
}
