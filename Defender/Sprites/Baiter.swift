//
//  Baiter.swift
//  Defender
//
//  Created by Jonathan French on 11.12.26.
//

import Foundation
import SwiftUI
import Combine

public enum BaiterState {
    case hunting, exploding,dead
}

final class BaiterArray:ObservableObject, Arrayable {
    @Published
    var baiters:[Baiter] = []
    
    func move(dt:TimeInterval){}
    
    func move(dt:TimeInterval, target:CGPoint) {
        for baiter in baiters {
            if baiter.delete {
                remove(id: baiter.id)
                continue
            }
            baiter.move(dt: dt, target: target)
            baiter.flash.update(dt: dt)
        }
    }
    
    func remove(id:UUID) {
        if let index = baiters.firstIndex(where: {$0.id == id}) {
            baiters.remove(at: index)
        }
    }
    
    func add(position: CGPoint,metrics:LayoutMetrics) {
        let baiter = Baiter(worldPosition: position, metrics: metrics)
        baiters.append(baiter)
    }
    
    func reset(){
        baiters.removeAll()
    }
    
    func updatePositions(deltaTime:TimeInterval,wrappedCameraOffsetX:CGFloat,target:CGPoint) {
        move(dt: deltaTime,target: target)
        for baiter in baiters {
            baiter.screenPosition(wrappedCameraOffsetX: wrappedCameraOffsetX)
        }
    }
}


final class Baiter:SpritePhysics {
    @Published
    var state:BaiterState = .hunting
    
    var cruiseSpeed: CGFloat = 90
    var cruiseDirection: CGFloat = 1
    var cruiseHeight: CGFloat = 100
    
    var verticalSmoothing: CGFloat = 3.0
    var facingRight = true
    
    
    // MARK: - Init
    
    init(worldPosition: CGPoint, metrics: LayoutMetrics) {
        
        super.init(
            worldPosition: worldPosition,
            frameSize: GameConstants.Size.Baiter,
            metrics: metrics
        )
        gravity = 0
        friction = 0
        setImages()
        self.currentFrame = frames[0]
    }
    
    func move(dt: CGFloat, target: CGPoint) {
        guard state == .hunting else { return }
        
        let worldWidth = metrics!.worldWidth
        
        var dx = target.x - worldPosition.x
        
        if dx > worldWidth / 2 {
            dx -= worldWidth
        } else if dx < -worldWidth / 2 {
            dx += worldWidth
        }
        
        let dy = target.y - worldPosition.y
        let distance = hypot(dx, dy)
        
        guard distance > 1 else { return }
        
        let speed: CGFloat = 140
        let movement = min(speed * dt, distance)
        
        worldPosition.x += (dx / distance) * movement
        worldPosition.y += (dy / distance) * movement
        
        worldPosition.x = worldPosition.x.truncatingRemainder(dividingBy: worldWidth)
        
        if worldPosition.x < 0 {
            worldPosition.x += worldWidth
        }
        if dx < 0 {
            currentFrame = frames[0]
        } else if dx > 0 {
            currentFrame = frames[1]
        }
    }
    
    
    // MARK: - Images
    
    func setImages() {
        
        for i in 0..<3 {
            frames.append(
                getTile(name: "Baiter", xPos: i, width: 48, height: 32)!
            )
        }
    }
}

struct BaiterView: View {
    @ObservedObject var baiter:Baiter
    var body: some View {
        if baiter.state != .dead {
            ZStack {
                FlashingSpriteImage(
                    image: baiter.currentFrame,
                    isWhite: baiter.flash.isWhite
                )
                .aspectRatio(contentMode: .fit)
                .frame(width: baiter.frameSize.width * 1.8, height: baiter.frameSize.height * 1.8)
                .allowsHitTesting(false)
            }.position(baiter.position)
            
        }
    }
}
