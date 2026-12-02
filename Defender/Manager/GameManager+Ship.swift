//
//  GameManager+Ship.swift
//  Defender
//
//  Created by Jonathan French on 1.12.26.
//

import Foundation
import SwiftUI

extension GameManager {
    
    func explodeShip() {
        for index in explosionParticles.indices {
            explosionParticles[index].x +=
                explosionParticles[index].velocityX * dt

            explosionParticles[index].y +=
                explosionParticles[index].velocityY * dt
        }
    }
    
    func startShipExplosion() {
        guard let ship else { return }

        explosionParticles.removeAll()
        explosionColourIndex = 0
        explosionFrameCount = 0
        explosionElapsed = 0
        explosionActive = true

        let centreX = ship.position.x
        let centreY = ship.position.y

        while explosionParticles.count < 128 {

            let vx = CGFloat.random(in: -1.0...1.0) *
                     CGFloat.random(in: 0.1...1.0)

            let vy = CGFloat.random(in: -2.0...1.0) *
                     CGFloat.random(in: 0.1...1.0)

            // Avoid particles travelling too quickly diagonally.
            if abs(vx) + abs(vy) / 2 >= 1.4 {
                continue
            }

            explosionParticles.append(
                ExplosionParticle(
                    x: centreX,
                    y: centreY,
                    velocityX: vx,
                    velocityY: vy
                )
            )
        }
    }
    
    func updateShipExplosion(deltaTime dt: CGFloat) {
        guard explosionActive else { return }
        explosionElapsed += dt

        if explosionElapsed >= explosionDuration {
            explosionActive = false
            explosionParticles.removeAll()
            return
        }
        
        for index in explosionParticles.indices {
            explosionParticles[index].x +=
                explosionParticles[index].velocityX * dt * 180

            explosionParticles[index].y +=
                explosionParticles[index].velocityY * dt * 180
        }

        // Remove particles outside the playfield.
        explosionParticles.removeAll {
            $0.x < 0 ||
            $0.x > metrics?.width ?? 0 ||
            $0.y < 0 ||
            $0.y > metrics?.height ?? 0
        }

        // Original colour timing: 56 frames initially, then 4 frames.
        explosionFrameCount += Int(dt * 60)

        let colourDelay = explosionColourIndex == 0 ? 56 : 4

        if explosionFrameCount >= colourDelay {
            explosionFrameCount = 0
            explosionColourIndex += 1

            explosionColourIndex = min(
                explosionColourIndex + 1,
                12
            )
            
//            if explosionColourIndex >= 14 {
//                explosionActive = false
//                explosionParticles.removeAll()
//            }
        }
    }
}
