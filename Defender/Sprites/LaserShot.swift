//
//  LaserShot.swift
//  Defender
//
//  Created by Jonathan French on 1.12.26.
//

import SwiftUI

struct LaserShot: Identifiable {
    let id = UUID()
    
    var worldX: CGFloat
    let y: CGFloat
    let direction: CGFloat
    let beamLength: CGFloat
    var isAbsorbing = false
    var absorptionDistance: CGFloat = 0
    var tip: CGPoint {
        CGPoint(
            x: worldX,
            y: y
        )
    }

//    func screenTip(cameraOffsetX: CGFloat) -> CGPoint {
//        CGPoint(
//            x: worldX - cameraOffsetX,
//            y: y
//        )
//    }
    
    func screenTip(cameraOffsetX: CGFloat) -> CGPoint {
        CGPoint(
            x: worldX + direction * beamLength - cameraOffsetX,
            y: y
        )
    }
    var colourIndex: Int = 0
    var absorptionLength: CGFloat = 0

    let laserColours: [Color] = [
        .white,
        .cyan,
        .yellow,
        .green,
        .orange,
        .red,
        .purple
    ]

    mutating func startAbsorbing(at distance: CGFloat) {
        guard !isAbsorbing else { return }

        isAbsorbing = true
        absorptionDistance = 0
        absorptionLength = max(0, min(distance, beamLength))
    }
    mutating func startAbsorbing() {
        guard !isAbsorbing else { return }
        isAbsorbing = true
        absorptionDistance = 0
    }
    
    func checkCollision(
        with point: CGPoint,
        cameraOffsetX: CGFloat
    ) -> Bool {
        guard !isAbsorbing else {return false} // no 2 birds 1 stone
        let startX = worldX - cameraOffsetX
        let endX = startX + direction * beamLength

        let minX = min(startX, endX)
        let maxX = max(startX, endX)

        return point.x >= minX &&
               point.x <= maxX &&
               abs(point.y - y) <= 6
    }
}

