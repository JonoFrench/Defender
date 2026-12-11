//
//  Mutant.swift
//  Defender
//
//  Created by Jonathan French on 7.12.26.
//

import Foundation
import SwiftUI
import Combine

public enum MutantState {
    case hunting, exploding,dead
}

final class MutantArray:ObservableObject, Arrayable {
    @Published
    var mutants:[Mutant] = []
    
    func move(dt:TimeInterval){}
    
    func move(dt:TimeInterval, target:CGPoint) {
        for mutant in mutants {
            if mutant.delete {
                remove(id: mutant.id)
                continue
            }
            mutant.move(dt: dt, target: target)
            mutant.flash.update(dt: dt)
        }
    }
    
    func remove(id:UUID) {
        if let index = mutants.firstIndex(where: {$0.id == id}) {
            mutants.remove(at: index)
        }
    }
    
    func add(position: CGPoint,metrics:LayoutMetrics) {
        let mutant = Mutant(worldPosition: position, metrics: metrics)
        mutants.append(mutant)
    }
    
    func reset(){
        mutants.removeAll()
    }
    
    func updatePositions(deltaTime:TimeInterval,wrappedCameraOffsetX:CGFloat,target:CGPoint) {
        move(dt: deltaTime,target: target)
        for mutant in mutants {
            mutant.screenPosition(wrappedCameraOffsetX: wrappedCameraOffsetX)
        }
    }
}


final class Mutant:SpritePhysics {
    @Published
    var state:MutantState = .hunting
    
    var cruiseSpeed: CGFloat = 90
    var cruiseDirection: CGFloat = 1
    var cruiseHeight: CGFloat = 100
    
    var verticalSmoothing: CGFloat = 3.0
    var facingRight = true
    
    
    // MARK: - Init
    
    init(worldPosition: CGPoint, metrics: LayoutMetrics) {
        
        super.init(
            worldPosition: worldPosition,
            frameSize: GameConstants.Size.Mutant,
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
                getTile(name: "Mutant", xPos: i, width: 48, height: 32)!
            )
        }
    }
}

struct MutantView: View {
    @ObservedObject var mutant:Mutant
    var body: some View {
        if mutant.state != .dead {
            ZStack {
                FlashingSpriteImage(
                    image: mutant.currentFrame,
                    isWhite: mutant.flash.isWhite
                )
                .aspectRatio(contentMode: .fit)
                .frame(width: mutant.frameSize.width * 1.8, height: mutant.frameSize.height * 1.8)
                .allowsHitTesting(false)
            }.position(mutant.position)
            
        }
    }
}
