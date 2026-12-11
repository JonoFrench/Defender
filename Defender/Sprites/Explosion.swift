//
//  Explosion.swift
//  Defender
//
//  Created by Jonathan French on 8.12.26.
//

import Foundation
import SwiftUI
import Combine

final class ExplosionArray:ObservableObject {
    @Published
    var explosions:[Explosion] = []

    func remove(id:UUID) {
        if let index = explosions.firstIndex(where: {$0.id == id}) {
            explosions.remove(at: index)
        }
    }

    func add(type:ExplosionType,time:ExplosionTime,eSize:ExplosionSize, worldPosition: CGPoint, particles:Int,color:Color, metrics: LayoutMetrics) {
        let explosion = Explosion(type: type,time:time,eSize:eSize, worldPosition: worldPosition, particles: particles, color: color, metrics: metrics)

        explosions.append(explosion)
    }
    
    func add(position: CGPoint, metrics: LayoutMetrics) {
        add(type: .all,time:.medium,eSize: .medium, worldPosition: position, particles: 90, color: .white, metrics: metrics)
    }
    
    
    func reset(){
        explosions.removeAll()
    }
    
    func updatePositions(deltaTime:TimeInterval,wrappedCameraOffsetX:CGFloat) {
        for explosion in explosions {
            if explosion.delete {
                remove(id: explosion.id)
            } else {
                explosion.updateExplosion(dt: deltaTime)
            }
        }
    }
}

enum ExplosionType {
    case top,all,bottom
}

enum ExplosionTime:CGFloat {
    case short = 1.0, medium = 2.0, long = 3.0
}

enum ExplosionSize:CGFloat {
    case small = 2.0, medium = 4.0, large = 6.0
}

final class Explosion:ObservableObject,Identifiable {
    let id:UUID = UUID()
    let type:ExplosionType
    let explosionSize:ExplosionSize
    let explosionTime:ExplosionTime
    
    var metrics:LayoutMetrics?
    @Published
    var position:CGPoint = .zero
    var worldPosition:CGPoint = .zero
    @Published
    var explosionParticles: [ExplosionParticle] = []
    var explosionElapsed: CGFloat = 0
    var explosionDuration: CGFloat = 2.0
    var explosionColor:Color = .white
    var particles = 90
    var delete = false
    var angle:CGFloat = .zero
    // MARK: - Init

    init(type:ExplosionType,time:ExplosionTime,eSize:ExplosionSize, worldPosition: CGPoint, particles:Int,color:Color, metrics: LayoutMetrics) {
        self.metrics = metrics
        self.type = type
        self.explosionSize = eSize
        self.explosionTime = time
        self.position = worldPosition
        self.worldPosition = worldPosition
        self.particles = particles
        self.explosionColor = color
        self.explosionDuration = explosionTime.rawValue
        startExplosion()
    }
    
    func startExplosion() {
        for _ in 0..<particles {

            switch type {
            case .top:
                angle = CGFloat.random(in: -.pi...0)
            case .bottom:
                angle = CGFloat.random(in: 0...(.pi))
            case .all:
                angle = CGFloat.random(in: 0...(2 * .pi))
            }
            let speed = CGFloat.random(in: 0.5...2.0)

            explosionParticles.append(
                ExplosionParticle(
                    x: 0,
                    y: 0,
                    velocityX: cos(angle) * speed,
                    velocityY: sin(angle) * speed
                )
            )
        }
    }
    
    func updateExplosion(dt: CGFloat) {
        explosionElapsed += dt
        guard explosionElapsed < explosionDuration else {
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
}

struct ExplosionArrayView: View {
    @ObservedObject var explosionsArray: ExplosionArray
    var wrappedCameraOffsetX: CGFloat

    var body: some View {
        ForEach(explosionsArray.explosions) { explosion in
            ExplosionView(
                explosion: explosion,
                wrappedCameraOffsetX: wrappedCameraOffsetX
            )
        }
    }
}

struct ExplosionView: View {
    @ObservedObject var explosion: Explosion
    var wrappedCameraOffsetX: CGFloat

    var body: some View {
        Canvas { context, size in
            let progress = explosion.explosionElapsed / explosion.explosionDuration
            let alpha = 1 - min(progress, 1)
            let centreX = explosion.worldPosition.x - wrappedCameraOffsetX
            let worldWidth = explosion.metrics!.worldWidth

            for particle in explosion.explosionParticles {
                var x = particle.x - wrappedCameraOffsetX

                if x < -worldWidth / 2 {
                    x += worldWidth
                } else if x > worldWidth / 2 {
                    x -= worldWidth
                }

                let rect = CGRect(
                    x: centreX + particle.x,
                    y: explosion.worldPosition.y + particle.y,
                    width: explosion.explosionSize.rawValue,
                    height: explosion.explosionSize.rawValue
                )
                
                context.fill(
                    Path(rect),
                    with: .color(explosion.explosionColor.opacity(alpha))
                )
            }
        }
        .allowsHitTesting(false)
    }
}
