//
//  SpriteView.swift
//  Deefender
//
//  Created by Jonathan French on 26.04.26.
//

import SwiftUI

struct ShipView: View {

//    @Environment(GameManager.self) var manager
    @EnvironmentObject var manager: GameManager
    @Environment(\.layoutMetrics) private var metrics

    @ObservedObject var ship: Ship

    var body: some View {

        ZStack {

            Canvas { context, size in

                guard ship.thrustActive else { return }

                let pattern = ship.thrustPatterns[ship.thrustPatternIndex]

                let pixelSize: CGFloat = 3
                let shipWidth = metrics.uiScale * ship.frameSize.width

                for (index, active) in pattern.enumerated() where active {

                    let column = index % 5
                    let row = index / 5

                    // Thrust appears behind the ship
                    let x = manager.facingRight
                        ? CGFloat(column) * pixelSize
                        : 15 + shipWidth + CGFloat(column) * pixelSize

                    let y = size.height / 2 - 4.5 + CGFloat(row) * pixelSize

                    let rect = CGRect(
                        x: x,
                        y: y,
                        width: pixelSize,
                        height: pixelSize
                    )

                    context.fill(Path(rect), with: .color(.white))
                }
            }
            .frame(
                width: metrics.uiScale * ship.frameSize.width + 30,
                height: metrics.uiScale * ship.frameSize.height
            )
            .position(ship.position)

            // Ship
            
            FlashingSpriteImage(
                image: ship.currentFrame,
                isWhite: ship.flash.isWhite
            )
//            Image(uiImage: manager.facingRight ? ship.frames[0] : ship.frames[1])
//                .resizable()
//                .aspectRatio(contentMode: .fit)
                .frame(
                    width: metrics.uiScale * ship.frameSize.width,
                    height: metrics.uiScale * ship.frameSize.height
                )
                .position(ship.position)
                .allowsHitTesting(false)
        }
    }
}
