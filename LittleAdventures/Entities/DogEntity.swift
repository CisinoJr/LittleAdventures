//
//  DogEntity.swift
//  LittleAdventures
//
//  Created by Cisino Junior on 01/02/26.
//

import GameplayKit
import SpriteKit

final class DogEntity: GKEntity {

	init(position: CGPoint, follow target: SKNode) {
		super.init()

		let sprite = SpriteComponent(
			textureName: "dog_idle_0",
			size: CGSize(width: 32, height: 32),
			position: position,
			z: 9
		)

		let animation = SpriteAnimationComponent(
			node: sprite.node,
			idle: ["dog_idle_0", "dog_idle_1"],
			walk: ["dog_walk_0", "dog_walk_1"]
		)

		addComponent(sprite)
		addComponent(animation)
		addComponent(MovementComponent(speed: 140))
		addComponent(FollowComponent(target: target))
	}

	required init?(coder: NSCoder) {
		fatalError("init(coder:) has not been implemented")
	}
}
