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
    case cruising, exploding, dead
}

final class MutantArray:ObservableObject, Arrayable {
    let population = 5
    
    @Published
    var mutants:[Mutant] = []
        
    func move(dt:TimeInterval) {
        for mutant in mutants {
            if mutant.delete {
                remove(id: mutant.id)
                continue
            }
            mutant.move(dt: dt)
            mutant.flash.update(dt: dt)
            if mutant.state == .exploding {
                mutant.updateExplosion(dt: CGFloat(dt))
            }
        }
        objectWillChange.send()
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
    
    func updatePositions(deltaTime:TimeInterval,wrappedCameraOffsetX:CGFloat) {
        move(dt: deltaTime)
        for mutant in mutants {
            mutant.screenPosition(wrappedCameraOffsetX: wrappedCameraOffsetX)
        }
    }
}


final class Mutant:SpritePhysics {
    @Published
    var state:MutantState = .cruising
    var explosionParticles: [ExplosionParticle] = []
    var explosionElapsed: CGFloat = 0
    let explosionDuration: CGFloat = 2.0

    var cruiseSpeed: CGFloat = 90
    var cruiseDirection: CGFloat = 1
    var cruiseHeight: CGFloat = 100
    
    var verticalSmoothing: CGFloat = 3.0
    
    
    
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
    
    func move(dt: CGFloat) {
        guard state == .cruising else {
            velocity = .zero
            return
        }

        velocity.dx = cruiseSpeed * cruiseDirection
        velocity.dy = 0

        worldPosition.x += velocity.dx * dt

        let worldWidth: CGFloat = 2048

        if worldPosition.x <= 0 {
            worldPosition.x = 0
            cruiseDirection = 1
        } else if worldPosition.x >= worldWidth {
            worldPosition.x = worldWidth
            cruiseDirection = -1
        }

        // Follow terrain
        let terrainIndex = Int(worldPosition.x / 2) % metrics!.terrain.count
        let altitude = CGFloat(metrics!.terrain[terrainIndex])

        let terrainY = 260 + (altitude - 224)
        let targetY = terrainY - cruiseHeight
        let smoothing = 1 - exp(-verticalSmoothing * dt)

        worldPosition.y += (targetY - worldPosition.y) * smoothing

    }
    
    
    
    func startExplosion() {

        state = .exploding
        explosionElapsed = 0
        explosionParticles.removeAll()
        flash.start()
        for _ in 0..<60 {

            // Upper semicircle
//            let angle = CGFloat.random(in: -.pi...0)
            //whole
            let angle = CGFloat.random(in: 0...(2 * .pi))
// bottom
//            let angle = CGFloat.random(in: 0...(.pi))
            
            let speed = CGFloat.random(in: 0.5...2.0)

            explosionParticles.append(
                ExplosionParticle(
                    x: position.x,
                    y: position.y,
                    velocityX: cos(angle) * speed,
                    velocityY: sin(angle) * speed
                )
            )
        }
    }
    
    func updateExplosion(dt: CGFloat) {

        explosionElapsed += dt

        guard explosionElapsed < explosionDuration else {
            state = .dead
            delete = true
            explosionParticles.removeAll()
            return
        }

        for index in explosionParticles.indices {

            explosionParticles[index].x +=
                explosionParticles[index].velocityX * dt * 60 * 2

            explosionParticles[index].y +=
                explosionParticles[index].velocityY * dt * 60 * 2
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
        if !mutant.delete {
            if mutant.state == .exploding {
                
                Canvas { context, size in
                    
                    let progress =
                    mutant.explosionElapsed / mutant.explosionDuration
                    
                    let alpha = 1 - min(progress, 1)
                    
                    for particle in mutant.explosionParticles {
                        
                        let rect = CGRect(
                            x: particle.x,
                            y: particle.y,
                            width: 4,
                            height: 4
                        )
                        
                        context.fill(
                            Path(rect),
                            with: .color(.red.opacity(alpha))
                        )
                    }
                }
                .allowsHitTesting(false)
            }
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
}
