//
//  TapMoveComponent.swift
//  LittleAdventures
//
//  Created by Cisino Junior on 01/02/26.
//

import GameplayKit
import SpriteKit

final class TapMoveComponent: GKComponent {

	private var target: CGPoint?

	override init() {
		super.init()
	}

	func move(to point: CGPoint) {
		target = point
	}

	override func update(deltaTime seconds: TimeInterval) {
		guard
			let sprite = entity?.component(ofType: SpriteComponent.self),
			let movement = entity?.component(ofType: MovementComponent.self)
		else { return }

		// If there is no target, gently slow down
		guard let target else {
			movement.desiredVelocity = .zero
			return
		}

		let dx = target.x - sprite.node.position.x
		let dy = target.y - sprite.node.position.y
		let distance = hypot(dx, dy)

		// Small epsilon to avoid oscillation near the goal
		let arriveRadius: CGFloat = 6
		if distance < arriveRadius {
			movement.desiredVelocity = .zero
			self.target = nil
			return
		}

		// Normalized direction toward target
		let inv = 1.0 / max(distance, 0.0001)
		let dir = CGVector(dx: dx * inv, dy: dy * inv)

		// Desired velocity is the direction (speed applied in MovementComponent)
		movement.desiredVelocity = dir
	}

	required init?(coder: NSCoder) {
		fatalError()
	}
}

