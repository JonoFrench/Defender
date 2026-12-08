//
//  GameStructures.swift
//  Defender
//
//  Created by Jonathan French on 1.12.26.
//

import Foundation
import SwiftUI

struct ExplosionParticle: Identifiable {
    let id = UUID()

    var x: CGFloat
    var y: CGFloat

    var velocityX: CGFloat
    var velocityY: CGFloat

    var isAlive = true
}

struct PolygonCollider:Identifiable {
    let id:UUID = UUID()
    let vertices: [CGPoint]
    var restitution: CGFloat = 0.8
    var friction: CGFloat = 0.2

    var isSolid: Bool = true
    var colour: Color = .white
    var path: Path {

        var path = Path()

        guard let first = vertices.first else {
            return path
        }

        path.move(to: first)

        for vertex in vertices.dropFirst() {
            path.addLine(to: vertex)
        }

        path.closeSubpath()

        return path
    }
}

struct SpriteFlash {

    private(set) var elapsed: CGFloat = 0
    private(set) var isActive = false
    private(set) var isFinished = false

    let duration: CGFloat = 0.5
    let flashInterval: CGFloat = 0.08

    var isWhite: Bool {
        isActive &&
        Int(elapsed / flashInterval).isMultiple(of: 2)
    }

    mutating func start() {
        elapsed = 0
        isActive = true
    }

    mutating func update(dt: CGFloat) {
        guard isActive else { return }

        elapsed += dt

        if elapsed >= duration {
            isActive = false
            isFinished = true
        }
    }
}


