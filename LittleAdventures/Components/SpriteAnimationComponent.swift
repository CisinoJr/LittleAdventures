//
//  SpriteAnimationComponent.swift
//  LittleAdventures
//
//  Created by Cisino Junior on 01/02/26.
//


import GameplayKit
import SpriteKit

final class SpriteAnimationComponent: GKComponent {

    enum AnimationState {
        case idle
        case walk
    }

    private let node: SKSpriteNode
    private let idleFrames: [SKTexture]
    private let walkFrames: [SKTexture]

    private var currentState: AnimationState?

    init(
        node: SKSpriteNode,
        idle: [String],
        walk: [String],
        frameDuration: TimeInterval = 0.25
    ) {
        self.node = node

        self.idleFrames = idle.map {
            let t = SKTexture(imageNamed: $0)
            t.filteringMode = .nearest
            return t
        }

        self.walkFrames = walk.map {
            let t = SKTexture(imageNamed: $0)
            t.filteringMode = .nearest
            return t
        }

        super.init()
    }

	override func update(deltaTime seconds: TimeInterval) {
		guard let movement = entity?.component(ofType: MovementComponent.self) else { return }
		let moving = movement.isMoving
		play(moving ? .walk : .idle)
	}

    func play(_ state: AnimationState) {
        guard currentState != state else { return }
        currentState = state

        node.removeAllActions()

        let frames = (state == .idle) ? idleFrames : walkFrames
        let action = SKAction.repeatForever(
            SKAction.animate(with: frames, timePerFrame: 0.25)
        )

        node.run(action)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

