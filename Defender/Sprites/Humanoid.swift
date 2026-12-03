//
//  Humanoid.swift
//  Defender
//
//  Created by Jonathan French on 2.12.26.
//

import Foundation
import SwiftUI

final class HumanoidArray:Arrayable {
    let population = 10
    
    var humanoids:[Humanoid] = []
        
    func move(dt:TimeInterval) {
        for humanoid in humanoids {
            humanoid.move(dt: dt)
            if humanoid.delete {
                remove(id: humanoid.id)
            }
        }
    }

    func remove(id:UUID) {
        if let index = humanoids.firstIndex(where: {$0.id == id}) {
            humanoids.remove(at: index)
        }
    }

    func add(position: CGPoint,metrics:LayoutMetrics) {
        let humanoid = Humanoid(worldPosition: position, metrics: metrics)
        humanoids.append(humanoid)
    }
    
    func reset(){
        humanoids.removeAll()
    }
    
    func spawn(metrics:LayoutMetrics,worldWidth:CGFloat) {
        for _ in 0..<population {
            let worldX = CGFloat.random(in: 0..<worldWidth)
            let worldY = CGFloat.random(in: 84...350)
            add(position: CGPoint(x: worldX, y: worldY), metrics: metrics)
        }
    }
    
    func updatePositions(wrappedCameraOffsetX:CGFloat) {
//        print("cameraOffsetX \(cameraOffsetX)")
        for humanoid in humanoids {
            humanoid.screenPosition(wrappedCameraOffsetX: wrappedCameraOffsetX)
//            humanoid.radarPosition(radarSize: CGSize(width: 4, height: 2))
        }
    }
}


final class Humanoid:SpritePhysics {
    // MARK: - Init

    init(worldPosition: CGPoint, metrics: LayoutMetrics) {
        
        super.init(
            worldPosition: worldPosition,
            frameSize: GameConstants.Size.Mutant,
            metrics: metrics
        )
    }
    
    func move(dt: CGFloat) {
        
    }

}

struct HumanoidView: View {
    @ObservedObject var humanoid:Humanoid
    var body: some View {
        ZStack {
            Image("Humanoid")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: humanoid.frameSize.width * 1.8, height: humanoid.frameSize.height * 1.8)
                .position(humanoid.position)
                .allowsHitTesting(false)
        }
    }
}
