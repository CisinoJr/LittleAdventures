//
//  FollowComponent.swift
//  LittleAdventures
//
//  Created by Cisino Junior on 01/02/26.
//

import GameplayKit
import SpriteKit

final class FollowComponent: GKComponent {

	weak var target: SKNode?
	let minDistance: CGFloat

	init(target: SKNode, minDistance: CGFloat = 28) {
		self.target = target
		self.minDistance = minDistance
		super.init()
	}

	override func update(deltaTime seconds: TimeInterval) {
		guard
			let target,
			let sprite = entity?.component(ofType: SpriteComponent.self),
			let movement = entity?.component(ofType: MovementComponent.self)
		else { return }

		let node = sprite.node

		let dx = target.position.x - node.position.x
		let dy = target.position.y - node.position.y
		let dist = hypot(dx, dy)

		if dist < minDistance {
			movement.desiredVelocity = CGVector.zero
			return
		}

		movement.desiredVelocity = CGVector(
			dx: dx / dist,
			dy: dy / dist
		)
	}

	required init?(coder: NSCoder) {
		fatalError()
	}
}
