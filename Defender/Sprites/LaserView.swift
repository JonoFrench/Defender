//
//  LaserView.swift
//  Defender
//
//  Created by Jonathan French on 1.12.26.
//

import SwiftUI

struct LaserView: View {

//    @Environment(GameManager.self) var manager
    @EnvironmentObject var manager: GameManager

    var body: some View {

        Canvas { context, size in

            for laser in manager.lasers {

                let screenX = laser.worldX - manager.cameraOffsetX
                let beamLength = laser.beamLength

                let segmentCount = 7
                let segmentLength =
                    beamLength / CGFloat(segmentCount * 2 - 1)

                for segment in 0..<segmentCount {

                    let start =
                        CGFloat(segment) * segmentLength * 2

                    let end = start + segmentLength

                    let absorption = laser.absorptionDistance

                    // Don't draw segments that have reached the target.
                    if laser.isAbsorbing &&
                        end + absorption >= beamLength {
                        continue
                    }

                    let adjustedStart = start + absorption
                    let adjustedEnd = end + absorption

                    var path = Path()

                    path.move(to: CGPoint(
                        x: screenX + laser.direction * adjustedStart,
                        y: laser.y
                    ))

                    path.addLine(to: CGPoint(
                        x: screenX + laser.direction * adjustedEnd,
                        y: laser.y
                    ))

                    context.stroke(
                        path,
                        with: .color(
                            laser.laserColours[laser.colourIndex]
                        ),
                        lineWidth: 2
                    )
                }
//                // Debug marker showing the laser tip
//                let tipX = screenX + laser.direction * beamLength
//
//                let tipRect = CGRect(
//                    x: tipX - 6,
//                    y: laser.y - 6,
//                    width: 12,
//                    height: 12
//                )
//
//                context.stroke(
//                    Path(ellipseIn: tipRect),
//                    with: .color(.yellow),
//                    lineWidth: 1
//                )
            }
        }
    }
}
