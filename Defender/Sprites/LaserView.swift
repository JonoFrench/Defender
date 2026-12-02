//
//  LaserView.swift
//  Defender
//
//  Created by Jonathan French on 1.12.26.
//

import SwiftUI

struct LaserView: View {

    @Environment(GameManager.self) var manager

    var body: some View {
        Canvas { context, size in
            for laser in manager.lasers {
                let screenX = laser.worldX - manager.cameraOffsetX

                let beamLength = size.width * 0.25
                let segmentCount = 7
                let segmentLength = beamLength / CGFloat(segmentCount * 2 - 1)

                for segment in 0..<segmentCount {
                    let start = CGFloat(segment) * segmentLength * 2
                    let end = start + segmentLength

                    var path = Path()
                    path.move(to: CGPoint(
                        x: screenX + laser.direction * start,
                        y: laser.y
                    ))
                    path.addLine(to: CGPoint(
                        x: screenX + laser.direction * end,
                        y: laser.y
                    ))

                    context.stroke(
                        path,
                        with: .color(laser.laserColours[laser.colourIndex]),
                        lineWidth: 2
                    )
                }
                
//                var path = Path()
//                path.move(to: CGPoint(x: screenX, y: laser.y))
//                path.addLine(to: CGPoint(
//                    x: screenX + laser.direction * 18,
//                    y: laser.y
//                ))
//
//                context.stroke(
//                    path,
//                    with: .color(.green),
//                    lineWidth: 2
//                )
            }
        }
    }
}
