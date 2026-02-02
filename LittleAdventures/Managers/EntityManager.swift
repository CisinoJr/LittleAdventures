//
//  EntityManager.swift
//  LittleAdventures
//
//  Created by Cisino Junior on 01/02/26.
//

import GameplayKit
import SpriteKit

/// Input is now provided via a joystick-driven InputState; tap movement is disabled.

final class EntityManager {

	private(set) var entities: [GKEntity] = []   // 🔴 ARRAY, NOT SET
	unowned let scene: GameScene

	init(scene: GameScene) {
		self.scene = scene
	}

	func add(_ entity: GKEntity) {
		entities.append(entity)

		if let node = entity.component(ofType: SpriteComponent.self)?.node {
			scene.world.addChild(node)
		}
	}

	func update(deltaTime: TimeInterval) {
		// 1️⃣ Input & AI (write desiredVelocity)
		for entity in entities {
			entity.component(ofType: FollowComponent.self)?
				.update(deltaTime: deltaTime)
		}

		// 2️⃣ Movement (consume desiredVelocity)
		for entity in entities {
			entity.component(ofType: MovementComponent.self)?
				.update(deltaTime: deltaTime)
		}

		// 3️⃣ Animations (react to movement)
		for entity in entities {
			entity.component(ofType: SpriteAnimationComponent.self)?
				.update(deltaTime: deltaTime)
		}
	}
}

