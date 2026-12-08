//
//  TerrainView.swift
//  Defender
//
//  Created by Jonathan French on 30.11.26.
//

import SwiftUI



struct TerrainView: View {
//    @Environment(GameManager.self) var manager
    @EnvironmentObject var manager: GameManager

    //private let pixelWidth: CGFloat = 2
    private let verticalScale: CGFloat = 1
    private var baseline: CGFloat {
        manager.terrainBaseline
    }
    var body: some View {

        Canvas { context, size in

            let terrain = manager.altitudes
            let count = terrain.count

            guard count > 0 else { return }

            let offset = manager.worldOffset

            let firstSample = Int(floor(offset))
            let fraction = offset - CGFloat(firstSample)

            let visibleSamples = Int(
                ceil(size.width / manager.metrics!.pixelWidth)
            ) + 2

            func terrainY(_ altitude: UInt8) -> CGFloat {
                baseline + CGFloat(Int(altitude) - 224) * verticalScale
            }
            var path = Path()

            let firstIndex = (
                firstSample % count + count
            ) % count
//            print("Terrain camera:", offset * manager.metrics!.pixelWidth)

            path.move(
                to: CGPoint(
                    x: -fraction * manager.metrics!.pixelWidth,
                    y: terrainY(terrain[firstIndex])
                )
            )

            for step in 1...visibleSamples {

                let sample = firstSample + step

                let index = (
                    sample % count + count
                ) % count

                let x = (CGFloat(step) - fraction) * manager.metrics!.pixelWidth

                let previousSample = sample - 1

                let previousIndex = (
                    previousSample % count + count
                ) % count

                let previousY = terrainY(terrain[previousIndex])
                let currentY = terrainY(terrain[index])

                path.addLine(
                    to: CGPoint(x: x, y: previousY)
                )

                path.addLine(
                    to: CGPoint(x: x, y: currentY)
                )
            }

//            context.stroke(
//                path,
//                with: .color(.brown),
//                lineWidth: 1
//            )
            var fillPath = path
            fillPath.addLine(to: CGPoint(x: size.width, y: size.height))
            fillPath.addLine(to: CGPoint(x: 0, y: size.height))
            fillPath.closeSubpath()

            context.fill(fillPath, with: .color(.black))
            context.stroke(path, with: .color(.brown), lineWidth: 1)
        }
//        .background(.black)
        .clipped()
    }
}

