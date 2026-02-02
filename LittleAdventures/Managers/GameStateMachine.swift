//
//  GameStateMachine.swift
//  LittleAdventures
//
//  Created by Cisino Junior on 01/02/26.
//


import GameplayKit

final class GameStateMachine {

    private let stateMachine: GKStateMachine

    init(scene: GameScene) {
        stateMachine = GKStateMachine(states: [
            IntroState(scene: scene),
            PlayingState(scene: scene),
            EndingState(scene: scene)
        ])
    }

    func start() {
        stateMachine.enter(IntroState.self)
    }
}
