//
//  Humanoid.swift
//  Defender
//
//  Created by Jonathan French on 2.12.26.
//

import Foundation
import SwiftUI
import Combine

public enum HumanoidState {
    case falling,landed,caught,exploding,dead
}

final class HumanoidArray:ObservableObject, Arrayable {
    let population = 10
    
    @Published
    var humanoids:[Humanoid] = []
        
    func move(dt:TimeInterval) {
        for humanoid in humanoids {
            if humanoid.delete {
                remove(id: humanoid.id)
                continue
            }
            humanoid.move(dt: dt)
            humanoid.flash.update(dt: dt)
            if humanoid.flash.isFinished {
                humanoid.state = .dead
                humanoid.delete = true
            }

            
//            if humanoid.state == .exploding {
//                humanoid.updateExplosion(dt: CGFloat(dt))
//            }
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
        humanoids.removeAll()
        for _ in 0..<population {
            let worldX = CGFloat.random(in: 0..<worldWidth)
            let worldY = CGFloat.random(in: 85...250)
            add(position: CGPoint(x: worldX, y: worldY), metrics: metrics)
        }
    }
    
    func updatePositions(deltaTime:TimeInterval,wrappedCameraOffsetX:CGFloat) {
        move(dt: deltaTime)
        for humanoid in humanoids {
            humanoid.screenPosition(wrappedCameraOffsetX: wrappedCameraOffsetX)
//            humanoid.radarPosition(radarSize: CGSize(width: 4, height: 2))
        }
    }
}


final class Humanoid:SpritePhysics {
    @Published
    var state:HumanoidState = .falling
    var explosionParticles: [ExplosionParticle] = []
    var explosionElapsed: CGFloat = 0
    let explosionDuration: CGFloat = 2.0
    // MARK: - Init

    init(worldPosition: CGPoint, metrics: LayoutMetrics) {
        
        super.init(
            worldPosition: worldPosition,
            frameSize: GameConstants.Size.Mutant,
            metrics: metrics
        )
        gravity = 1000.0
        friction = 0.5
        self.currentFrame = UIImage(named: "Humanoid")!
    }
    
    func move(dt: CGFloat) {
        guard state == .falling else {
            velocity = .zero
            return
        }

        // Gravity
        velocity.dy += gravity * dt

        // Air resistance
        velocity.dx *= friction
        velocity.dy *= friction
        
        // Move
//        position.x += velocity.dx * dt


        worldPosition.y += velocity.dy * dt
        
        if worldPosition.y > 270 {
            state = .landed
//            startExplosion()
        }
    }
//    func startExplosion() {
//
//        state = .exploding
//        explosionElapsed = 0
//        explosionParticles.removeAll()
//        flash.start()
//        for _ in 0..<128 {
//
//            // Upper semicircle
//            let angle = CGFloat.random(in: -.pi...0)
//            let speed = CGFloat.random(in: 0.5...2.0)
//
//            explosionParticles.append(
//                ExplosionParticle(
//                    x: position.x,
//                    y: position.y,
//                    velocityX: cos(angle) * speed,
//                    velocityY: sin(angle) * speed
//                )
//            )
//        }
//    }
//    
//    func updateExplosion(dt: CGFloat) {
//
//        explosionElapsed += dt
//
//        guard explosionElapsed < explosionDuration else {
//            state = .dead
//            delete = true
//            explosionParticles.removeAll()
//            return
//        }
//
//        for index in explosionParticles.indices {
//
//            explosionParticles[index].x +=
//                explosionParticles[index].velocityX * dt * 60 * 2
//
//            explosionParticles[index].y +=
//                explosionParticles[index].velocityY * dt * 60 * 2
//        }
//    }
}

struct HumanoidView: View {
    @ObservedObject var humanoid:Humanoid
    var body: some View {
//        if !humanoid.delete {
//            if humanoid.state == .exploding {
//                
//                Canvas { context, size in
//                    
//                    let progress =
//                    humanoid.explosionElapsed / humanoid.explosionDuration
//                    
//                    let alpha = 1 - min(progress, 1)
//                    
//                    for particle in humanoid.explosionParticles {
//                        
//                        let rect = CGRect(
//                            x: particle.x,
//                            y: particle.y,
//                            width: 3,
//                            height: 3
//                        )
//                        
//                        context.fill(
//                            Path(rect),
//                            with: .color(.white.opacity(alpha))
//                        )
//                    }
//                }
//                .allowsHitTesting(false)
//            }
//            if humanoid.state != .dead {
                ZStack {
                    FlashingSpriteImage(
                        image: humanoid.currentFrame,
                        isWhite: humanoid.flash.isWhite
                    )
                    .aspectRatio(contentMode: .fit)
                    .frame(width: humanoid.frameSize.width * 1.8, height: humanoid.frameSize.height * 1.8)
                    .allowsHitTesting(false)
                }.position(humanoid.position)
                
            }
//        }
//    }
}
