//
//  WifeEntity.swift
//  LittleAdventures
//
//  Created by Cisino Junior on 01/02/26.
//

import GameplayKit

final class WifeEntity: GKEntity {

	init(position: CGPoint) {
		super.init()

		let sprite = SpriteComponent(
			textureName: "wife_idle_0",
			size: CGSize(width: 48, height: 48),
			position: position,
			z: 10
		)

		let animation = SpriteAnimationComponent(
			node: sprite.node,
			idle: ["wife_idle_0", "wife_idle_1"],
			walk: ["wife_walk_0", "wife_walk_1"]
		)

		addComponent(sprite)
		addComponent(animation)
		addComponent(MovementComponent(speed: 180))
	}

	required init?(coder: NSCoder) {
		fatalError("init(coder:) has not been implemented")
	}
}

