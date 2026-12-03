//
//  RadarView.swift
//  Defender
//
//  Created by Jonathan French on 30.11.26.
//

import SwiftUI

struct RadarView: View {

    @Environment(GameManager.self) private var manager
    @Environment(\.layoutMetrics) private var metrics

    var body: some View {
        Canvas { context, size in

            let terrain = manager.altitudes
            // Draw the complete terrain, scrolling beneath the marker.

            let count = terrain.count
            let offset = manager.worldOffset

            let verticalCentre = size.height * 0.9
            let verticalScale: CGFloat = 0.25

            func radarY(_ altitude: CGFloat) -> CGFloat {
                verticalCentre + (altitude - 224) * verticalScale
            }
            var terrainPath = Path()

//            let samplesPerPixel = CGFloat(count) / size.width

            // Visible portion of the main terrain
             let visibleSamples = metrics.width / metrics.pixelWidth

             let markerWidth = ((visibleSamples / 100) * 80) /
                 CGFloat(count) * size.width

             let markerX = (size.width - markerWidth) / 2

            
            for x in 0..<Int(ceil(size.width)) {

                let radarSamplesPerPoint = CGFloat(count) / size.width

                let rawPosition = offset
                    + (CGFloat(x) - markerX) * radarSamplesPerPoint
                
                let worldPosition = rawPosition
                    .truncatingRemainder(dividingBy: CGFloat(count))

                let wrappedPosition = worldPosition < 0
                    ? worldPosition + CGFloat(count)
                    : worldPosition

                let index = Int(wrappedPosition)
                let nextIndex = (index + 1) % count
                let fraction = wrappedPosition - CGFloat(index)

                let altitude =
                    CGFloat(terrain[index]) * (1 - fraction) +
                    CGFloat(terrain[nextIndex]) * fraction

                let y = radarY(altitude)

                if x == 0 {
                    terrainPath.move(to: CGPoint(x: CGFloat(x), y: y))
                } else {
                    terrainPath.addLine(to: CGPoint(x: CGFloat(x), y: y))
                }
            }

            context.stroke(
                terrainPath,
                with: .color(.brown),
                lineWidth: 1
            )
            
            drawHumanoids()

            func drawHumanoidsx() {
                for humanoid in manager.humanoidArray.humanoids {
                    let point = humanoid.radarPosition(
                        offset: offset,
                        markerX: markerX,
                        radarSize: size
                    )

                    let rect = CGRect(
                        x: point.x - 3,
                        y: size.height / 2 - 3,
                        width: 6,
                        height: 6
                    )

                    context.fill(
                        Path(ellipseIn: rect),
                        with: .color(.green)
                    )
                }
            }
            func drawHumanoids(){
                for humanoid in manager.humanoidArray.humanoids {
                    let point = humanoid.radarPosition(
                        offset: offset,
                        markerX: markerX,
                        radarSize: size
                    )
                    let humanoidMinY: CGFloat = 84
                    let humanoidMaxY: CGFloat = 350

                    let normalisedY = (
                        humanoid.worldPosition.y - humanoidMinY
                    ) / (humanoidMaxY - humanoidMinY)

                    let radarY = normalisedY * size.height
                    //let radarY = size.height * 0.9
                     //   + (humanoid.worldPosition.y - 224) * 0.25
//                    let humanoidY = radarY(humanoid.worldPosition.y)
//                    let humanoidY = verticalCentre
//                        + (humanoid.worldPosition.y - 224) * verticalScale

                    
                    
                    let rect = CGRect(
                        x: point.x - 1,
                        y: radarY - 2,
                        width: 2,
                        height: 4
                    )

                    context.fill(Path(ellipseIn: rect), with: .color(.green))
                    
//                    print("Radar:", point.x, "World:", humanoid.worldPosition.x,
//                          "Offset:", offset, "Marker:", markerX)
                }
                
            }
            
            // Draw the viewport marker
            func drawMarker(at x: CGFloat, width: CGFloat) {

                let top: CGFloat = 1
                let bottom = size.height - 1
                let corner: CGFloat = 5

                var marker = Path()

                // Top and bottom
                marker.move(to: CGPoint(x: x, y: top))
                marker.addLine(to: CGPoint(x: x + width, y: top))

                marker.move(to: CGPoint(x: x, y: bottom))
                marker.addLine(to: CGPoint(x: x + width, y: bottom))

                // Short vertical corner sections
                marker.move(to: CGPoint(x: x, y: top))
                marker.addLine(to: CGPoint(x: x, y: top + corner))

                marker.move(to: CGPoint(x: x, y: bottom))
                marker.addLine(to: CGPoint(x: x, y: bottom - corner))

                marker.move(to: CGPoint(x: x + width, y: top))
                marker.addLine(to: CGPoint(x: x + width, y: top + corner))

                marker.move(to: CGPoint(x: x + width, y: bottom))
                marker.addLine(to: CGPoint(x: x + width, y: bottom - corner))

                context.stroke(
                    marker,
                    with: .color(.white),
                    lineWidth: 1
                )
            }

            // Handle wrapping at the end of the terrain
            if markerX + markerWidth <= size.width {
                drawMarker(at: markerX, width: markerWidth)
            } else {
                let firstWidth = size.width - markerX
                drawMarker(at: markerX, width: firstWidth)
                drawMarker(at: 0, width: markerWidth - firstWidth)
            }
        }
    }
}
