//
//  RadarView.swift
//  Defender
//
//  Created by Jonathan French on 30.11.26.
//

import SwiftUI

struct RadarView: View {
    
//    @Environment(GameManager.self) private var manager
    @EnvironmentObject var manager: GameManager
    @Environment(\.layoutMetrics) private var metrics
    @ObservedObject var humanoidArray:HumanoidArray
    @ObservedObject var landerArray:LanderArray
    @ObservedObject var mutantArray:MutantArray

    var body: some View {
        TimelineView(
            .animation(minimumInterval: 1.0 / 60.0, paused: false)
        ) { _ in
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
                let visibleSamples = metrics.width / metrics.pixelWidth
                let screenWidthOnRadar =
                (visibleSamples / CGFloat(count)) * size.width
                
                let markerWidth = screenWidthOnRadar * 0.6
                let markerX = (size.width - screenWidthOnRadar) / 2
                + screenWidthOnRadar * 0.1
                
                let screenLeftOnRadar = markerX - screenWidthOnRadar * 0.2
                
                for x in 0..<Int(ceil(size.width)) {
                    

                    let radarSamplesPerPoint = CGFloat(count) / size.width

                    let rawPosition = offset
                        + (CGFloat(x) - screenLeftOnRadar) * radarSamplesPerPoint
//                    let radarSamplesPerPoint = CGFloat(count) / size.width
                    

                    let screenInsetSamples = visibleSamples * 0.1

//                    let rawPosition = offset
//                        + screenInsetSamples
//                        + (CGFloat(x) - markerX) * radarSamplesPerPoint
                    
//                    let rawPosition = offset
//                    + (CGFloat(x) - markerX) * radarSamplesPerPoint
                    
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
                
                draw(type: humanoidArray.humanoids, color: .green)
                draw(type: landerArray.landers, color: .red)
                draw(type: mutantArray.mutants, color: .purple)
                drawMarker(at: markerX, width: markerWidth)
                
                
                func draw(type:[SpritePhysics],color:Color){
                    for t in type {
                        
                        
                        let point = t.radarPosition(
                            offset: offset,
                            screenLeftOnRadar: screenLeftOnRadar,
                            radarSize: size
                        )
                        
                        let normalisedY = (t.worldPosition.y - 84) / (350 - 60)
                        let radarY = normalisedY * size.height
                        //                        let MinY: CGFloat = 84
                        //                        let MaxY: CGFloat = 350
                        //
                        //                        let normalisedY = (
                        //                            t.worldPosition.y - MinY
                        //                        ) / (MaxY - MinY)
                        //
                        //                        let radarY = normalisedY * size.height
                        let rect = CGRect(
                            x: point.x,
                            y: radarY,
                            width: 2,
                            height: 4
                        )
                        
                        context.fill(Path(ellipseIn: rect), with: .color(color))
                        //                        print(
                        //                            "Radar:",
                        //                            "Time:", Date.now,
                        //                            "World X:", t.worldPosition.x,
                        //                            "Offset:", offset,
                        //                            "Radar X:", point.x
                        //                        )
                    }
                }
                
                // Draw the viewport marker
                func drawMarker(at x: CGFloat, width: CGFloat) {
                    
                    let top: CGFloat = 0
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
            }
        }
    }
}
