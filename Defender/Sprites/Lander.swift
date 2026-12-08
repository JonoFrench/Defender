//
//  Lander.swift
//  Defender
//
//  Created by Jonathan French on 5.12.26.
//

import Foundation
import SwiftUI
import Combine

public enum LanderState {
    case cruising, approaching, descending, abducting, mutating, exploding, dead
}

final class LanderArray:ObservableObject, Arrayable {
    let population = 10
    
    @Published
    var landers:[Lander] = []
        
    func move(dt:TimeInterval) {
        for lander in landers {
            if lander.delete {
                remove(id: lander.id)
                continue
            }
            lander.move(dt: dt)
            lander.flash.update(dt: dt)
            if lander.flash.isFinished {
                lander.state = .dead
                lander.delete = true
            }
//            if lander.state == .exploding {
//                lander.updateExplosion(dt: CGFloat(dt))
//            }
        }
//        objectWillChange.send()
    }

    func remove(id:UUID) {
        if let index = landers.firstIndex(where: {$0.id == id}) {
            landers.remove(at: index)
        }
    }

    func add(position: CGPoint,metrics:LayoutMetrics) {
        let lander = Lander(worldPosition: position, metrics: metrics)
        landers.append(lander)
    }
    
    func reset(){
        landers.removeAll()
    }
    
    func spawn(metrics:LayoutMetrics,worldWidth:CGFloat) {
        landers.removeAll()
        for _ in 0..<population {
            let worldX = CGFloat.random(in: 0..<worldWidth)
            let worldY = CGFloat.random(in: 85...250)
            add(position: CGPoint(x: worldX, y: worldY), metrics: metrics)
        }
    }
    
    func updatePositions(deltaTime:TimeInterval,wrappedCameraOffsetX:CGFloat) {
        move(dt: deltaTime)
        for lander in landers {
            lander.screenPosition(wrappedCameraOffsetX: wrappedCameraOffsetX)
        }
    }
}


final class Lander:SpritePhysics {
    @Published
    var state:LanderState = .cruising
    var explosionParticles: [ExplosionParticle] = []
    var explosionElapsed: CGFloat = 0
    let explosionDuration: CGFloat = 2.0

    var cruiseSpeed: CGFloat = 90
    var cruiseDirection: CGFloat = 1
    var cruiseHeight: CGFloat = 100
    
//    let terrainClearance: CGFloat = 60
    var verticalSmoothing: CGFloat = 3.0
    
    
    var humanoid: Humanoid?
    var targetHumanoidID: UUID?
    var approachSpeed: CGFloat = 120
    
    var descendSpeed: CGFloat = 70
    var abductSpeed: CGFloat = 100
    var pickupOffset: CGFloat = 12
    
    
    // MARK: - Init

    init(worldPosition: CGPoint, metrics: LayoutMetrics) {
        
        super.init(
            worldPosition: worldPosition,
            frameSize: GameConstants.Size.Lander,
            metrics: metrics
        )
        gravity = 0
        friction = 0
        //cruiseHeight = worldPosition.y
        self.currentFrame = UIImage(named: "Lander")!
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
    
    func selectTarget(
        from humanoids: [Humanoid],
        otherLanders: [Lander]
    ) -> Bool {

        let claimedIDs = Set(
            otherLanders.compactMap { $0.targetHumanoidID }
        )

        let availableTargets = humanoids.filter {
            $0.state == .falling &&
            !claimedIDs.contains($0.id)
        }

        guard let target = availableTargets.min(by: {
            abs($0.worldPosition.x - worldPosition.x)
            <
            abs($1.worldPosition.x - worldPosition.x)
        }) else {
            return false
        }

        targetHumanoidID = target.id
        state = .approaching
        return true
    }
    
    
    func approachx(target: Humanoid, dt: CGFloat) {
        let difference = target.worldPosition.x - worldPosition.x

        guard abs(difference) > 6 else {
            velocity.dx = 0
            return
        }

        cruiseDirection = difference > 0 ? 1 : -1

        velocity.dx = cruiseDirection * approachSpeed
        worldPosition.x += velocity.dx * dt
    }
    
    func approach(target: Humanoid, dt: CGFloat) {
        let difference = target.worldPosition.x - worldPosition.x

        if abs(difference) <= pickupOffset {
            velocity.dx = 0
            state = .descending
            return
        }

        cruiseDirection = difference > 0 ? 1 : -1
        velocity.dx = cruiseDirection * approachSpeed

        worldPosition.x += velocity.dx * dt
    }
    
    func descend(target: Humanoid, dt: CGFloat) {
        velocity.dx = 0
        velocity.dy = descendSpeed

        worldPosition.y += velocity.dy * dt
    }
    
    func abduct(dt: CGFloat) {
        guard state == .abducting,
              let humanoid else { return }

        worldPosition.y -= abductSpeed * dt

        let humanoidPosition = CGPoint(
            x: worldPosition.x,
            y: worldPosition.y + pickupOffset
        )

        humanoid.updateWorldPosition(worldPos: humanoidPosition)
        if worldPosition.y < 40 {
            state = .mutating
        }
    }
}

struct LanderView: View {
    @ObservedObject var lander:Lander
    var body: some View {
//        if !lander.delete {
            if lander.state == .exploding {
                
                Canvas { context, size in
                    
                    let progress =
                    lander.explosionElapsed / lander.explosionDuration
                    
                    let alpha = 1 - min(progress, 1)
                    
                    for particle in lander.explosionParticles {
                        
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
            if lander.state != .dead {
                ZStack {
                    FlashingSpriteImage(
                        image: lander.currentFrame,
                        isWhite: lander.flash.isWhite
                    )
                    .aspectRatio(contentMode: .fit)
                    .frame(width: lander.frameSize.width * 1.8, height: lander.frameSize.height * 1.8)
                    .allowsHitTesting(false)
                }.position(lander.position)
                
            }
        }
//    }
}
