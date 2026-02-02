//
//  MovementComponent.swift
//  LittleAdventures
//
//  Created by Cisino Junior on 01/02/26.
//

import GameplayKit
import SpriteKit

final class MovementComponent: GKComponent {

	let speed: CGFloat

	private(set) var currentVelocity = CGVector.zero
	var desiredVelocity = CGVector.zero
	private let acceleration: CGFloat = 8.0   // how quickly we reach desired velocity (units per second^2 in normalized space)
	private let damping: CGFloat = 6.0        // how quickly we slow down when no input

	// Optional world bounds
	var bounds: CGRect?

	// Whether the entity is considered moving (used by animations)
	var isMoving: Bool {
		abs(currentVelocity.dx) + abs(currentVelocity.dy) > 0.001
	}

	/// Apply joystick input. Expects a normalized direction in [-1, 1] for both axes.
	func applyJoystick(direction: CGVector) {
		// Clamp to unit circle to be safe
		let mag = max(1, sqrt(direction.dx * direction.dx + direction.dy * direction.dy))
		desiredVelocity = CGVector(dx: direction.dx / mag, dy: direction.dy / mag)
	}

	init(speed: CGFloat) {
		self.speed = speed
		super.init()
	}

	override func update(deltaTime seconds: TimeInterval) {
		guard let sprite = entity?.component(ofType: SpriteComponent.self) else { return }

		// Blend current velocity toward desired velocity using simple acceleration/damping
		let targetVel = desiredVelocity

		// Compute change needed
		let changeX = targetVel.dx - currentVelocity.dx
		let changeY = targetVel.dy - currentVelocity.dy

		// Apply acceleration toward target velocity
		let accel = acceleration * CGFloat(seconds)
		currentVelocity.dx += max(-abs(changeX), min(changeX, accel * (changeX >= 0 ? 1 : -1)))
		currentVelocity.dy += max(-abs(changeY), min(changeY, accel * (changeY >= 0 ? 1 : -1)))

		// Apply damping when no desired input
		if targetVel.dx == 0 && targetVel.dy == 0 {
			let damp = max(0, 1 - damping * CGFloat(seconds))
			currentVelocity.dx *= damp
			currentVelocity.dy *= damp

			if abs(currentVelocity.dx) < 0.001 { currentVelocity.dx = 0 }
			if abs(currentVelocity.dy) < 0.001 { currentVelocity.dy = 0 }
		}

		// Move sprite by velocity scaled by speed and delta time
		let dx = currentVelocity.dx * speed * CGFloat(seconds)
		let dy = currentVelocity.dy * speed * CGFloat(seconds)
		sprite.node.position.x += dx
		sprite.node.position.y += dy

		// Clamp to world bounds if provided
		if let b = bounds {
			var p = sprite.node.position
			p.x = min(max(p.x, b.minX), b.maxX)
			p.y = min(max(p.y, b.minY), b.maxY)
			sprite.node.position = p
		}
	}

	required init?(coder: NSCoder) {
		fatalError()
	}
}

