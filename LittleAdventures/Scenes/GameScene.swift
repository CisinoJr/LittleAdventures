//
//  GameScene.swift
//  LittleAdventures
//
//  Created by Cisino Junior on 01/02/26.
//

import SpriteKit
import GameplayKit

final class GameScene: SKScene {

	// MARK: - World
	private let backgroundNode = SKNode()
	private let worldNode = SKNode()

	var gameState: GameState!
	var inputState: InputState!

	// MARK: - Camera
	private let cameraNode = SKCameraNode()
	private let cameraOffset = CGPoint(x: 0, y: 140)
	private let cameraLerp: CGFloat = 0.12

	// MARK: - World config
	private let tileSize: CGFloat = 32
	private let tileLoadRadius: Int = 14
	private let pruneRadius: Int = 24

	// Camera look-ahead (prevents pop-in)
	private let cameraPreloadAhead: CGFloat = 32 * 10

	// MARK: - Streaming state
	private var generatedTiles: Set<String> = []
	private var pendingTiles: [(Int, Int)] = []
	private var pendingDecor: [(Int, Int)] = []

	private let tileBudgetPerFrame = 96
	private let decorBudgetPerFrame = 64
	private let pruneBudgetPerFrame = 64

	// MARK: - Entities
	private lazy var entityManager = EntityManager(scene: self)
	private var wife: WifeEntity!
	private var dog: DogEntity!
	private var hearts: [HeartEntity] = []

	private var lastUpdateTime: TimeInterval = 0

	// MARK: - Lifecycle
	override func didMove(to view: SKView) {
		backgroundColor = .black

		setupCamera()

		addChild(backgroundNode)
		addChild(worldNode)

		createBackgroundFill()
		spawnCharacters()
		spawnInitialHearts()
		streamTilesAroundCamera()
	}

	// MARK: - Camera
	private func setupCamera() {
		camera = cameraNode
		addChild(cameraNode)
		cameraNode.position = CGPoint(x: 0, y: 120)
	}

	// MARK: - Infinite Background (never show black)
	private func createBackgroundFill() {
		let baseTile = SKSpriteNode(imageNamed: "grass")
		baseTile.texture?.filteringMode = .nearest
		baseTile.size = CGSize(width: tileSize, height: tileSize)
		baseTile.anchorPoint = .zero
		baseTile.zPosition = -100

		let cols = 60
		let rowsAbove = 260
		let rowsBelow = 40     // 🔥 IMPORTANT

		for c in -cols...cols {
			for r in -rowsBelow...rowsAbove {
				let tile = baseTile.copy() as! SKSpriteNode
				tile.position = CGPoint(
					x: CGFloat(c) * tileSize,
					y: CGFloat(r) * tileSize
				)
				backgroundNode.addChild(tile)
			}
		}
	}

	// MARK: - Hearts
	private func spawnInitialHearts() {
		for i in 1...12 {
			let x = CGFloat(Int.random(in: -4...4)) * tileSize
			let y = CGFloat(i * 8) * tileSize

			let heart = HeartEntity(position: CGPoint(x: x, y: y))
			hearts.append(heart)
			entityManager.add(heart)
		}
	}

	private func checkHeartCollection() {
		guard let wifeNode = wife?.component(ofType: SpriteComponent.self)?.node else { return }

		for (index, heart) in hearts.enumerated().reversed() {
			guard let heartNode = heart.component(ofType: SpriteComponent.self)?.node else { continue }

			if hypot(
				heartNode.position.x - wifeNode.position.x,
				heartNode.position.y - wifeNode.position.y
			) < 20 {

				heartNode.removeFromParent()
				hearts.remove(at: index)
				gameState.heartsCollected += 1
			}
		}
	}

	// MARK: - Streaming (CAMERA-BASED)
	private func streamTilesAroundCamera() {

		let camPos = cameraNode.position

		let centerCol = Int(floor(camPos.x / tileSize))
		let centerRow = Int(floor((camPos.y + cameraPreloadAhead) / tileSize))

		let minCol = centerCol - tileLoadRadius
		let maxCol = centerCol + tileLoadRadius

		// 🔥 asymmetric vertical loading (camera looks UP)
		let minRow = centerRow - tileLoadRadius / 2
		let maxRow = centerRow + tileLoadRadius * 2

		var enqueued = generatedTiles
		for (c, r) in pendingTiles {
			enqueued.insert("\(c),\(r)")
		}

		for col in minCol...maxCol {
			for row in minRow...maxRow {
				let key = "\(col),\(row)"
				if enqueued.contains(key) { continue }
				pendingTiles.append((col, row))
			}
		}

		let roadFrequency: CGFloat = 2 * .pi / 28
		let roadAmplitude: CGFloat = 6
		let roadWidth = 3
		let zJitter: CGFloat = 0.001
		let stoneDensity: CGFloat = 0.06

		func isRoad(col: Int, row: Int) -> Bool {
			let wave = sin(CGFloat(row) * roadFrequency)
			let center = roadAmplitude * wave
			return abs(CGFloat(col) - center) <= CGFloat(roadWidth) * 0.5
		}

		var processed = 0
		while processed < tileBudgetPerFrame && !pendingTiles.isEmpty {
			let (col, row) = pendingTiles.removeFirst()
			let key = "\(col),\(row)"
			if generatedTiles.contains(key) { continue }

			let baseName = isRoad(col: col, row: row) ? "path" : "grass"
			let tile = SKSpriteNode(imageNamed: baseName)
			tile.texture?.filteringMode = .nearest
			tile.size = CGSize(width: tileSize, height: tileSize)
			tile.anchorPoint = CGPoint(x: 0.5, y: 0)
			tile.zPosition = CGFloat(row) * zJitter
			tile.position = CGPoint(
				x: CGFloat(col) * tileSize,
				y: CGFloat(row) * tileSize
			)

			tile.userData = ["gridKey": key, "type": "tile"]
			worldNode.addChild(tile)
			generatedTiles.insert(key)

			if baseName == "grass", CGFloat.random(in: 0...1) < stoneDensity {
				pendingDecor.append((col, row))
			}

			processed += 1
		}

		pruneFarNodes(centerCol: centerCol, centerRow: centerRow)
	}

	// MARK: - Pruning
	private func pruneFarNodes(centerCol: Int, centerRow: Int) {
		var removed = 0

		for node in worldNode.children {
			if removed >= pruneBudgetPerFrame { break }

			guard let data = node.userData,
				  let key = data["gridKey"] as? String else { continue }

			let col = Int(floor(node.position.x / tileSize))
			let row = Int(floor(node.position.y / tileSize))

			if abs(col - centerCol) > pruneRadius ||
			   abs(row - centerRow) > pruneRadius {

				generatedTiles.remove(key)
				node.removeFromParent()
				removed += 1
			}
		}
	}

	// MARK: - Spawn
	private func spawnCharacters() {
		let start = CGPoint(x: 0, y: 80)

		wife = WifeEntity(position: start)
		entityManager.add(wife)

		let wifeNode = wife.component(ofType: SpriteComponent.self)!.node

		dog = DogEntity(
			position: CGPoint(x: start.x - 40, y: start.y - 40),
			follow: wifeNode
		)
		entityManager.add(dog)
	}

	// MARK: - Update
	override func update(_ currentTime: TimeInterval) {
		if lastUpdateTime == 0 { lastUpdateTime = currentTime }
		let delta = min(max(currentTime - lastUpdateTime, 1/120), 1/20)
		lastUpdateTime = currentTime

		if let movement = wife?.component(ofType: MovementComponent.self) {
			movement.applyJoystick(direction: inputState.normalizedDirection)
		}

		entityManager.update(deltaTime: delta)
		updateCamera()
		streamTilesAroundCamera()
		checkHeartCollection()
	}

	private func updateCamera() {
		guard let wifeNode = wife?.component(ofType: SpriteComponent.self)?.node else { return }

		let target = CGPoint(
			x: wifeNode.position.x,
			y: wifeNode.position.y + cameraOffset.y
		)

		cameraNode.position.x += (target.x - cameraNode.position.x) * cameraLerp
		cameraNode.position.y += (target.y - cameraNode.position.y) * cameraLerp
	}

	var world: SKNode { worldNode }
}

