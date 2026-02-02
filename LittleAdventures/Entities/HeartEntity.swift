//
//  HeartEntity.swift
//  LittleAdventures
//
//  Created by Cisino Junior on 01/02/26.
//


import GameplayKit

final class HeartEntity: GKEntity {

    init(position: CGPoint) {
        super.init()

        let sprite = SpriteComponent(
            textureName: "heart",
            size: CGSize(width: 24, height: 24),
            position: position,
            z: 5
        )

        addComponent(sprite)
    }

    required init?(coder: NSCoder) {
        fatalError()
    }
}
