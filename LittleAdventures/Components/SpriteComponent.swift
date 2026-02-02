//
//  SpriteComponent.swift
//  LittleAdventures
//
//  Created by Cisino Junior on 01/02/26.
//

import SpriteKit
import GameplayKit

final class SpriteComponent: GKComponent {

	let node: SKSpriteNode

	init(textureName: String, size: CGSize, position: CGPoint, z: CGFloat) {
		let texture = SKTexture(imageNamed: textureName)
		texture.filteringMode = .nearest

		node = SKSpriteNode(texture: texture)
		node.size = size
		node.position = position
		node.zPosition = z

		super.init()
	}

	required init?(coder: NSCoder) {
		fatalError()
	}
}
