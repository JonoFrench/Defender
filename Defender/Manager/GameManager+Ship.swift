//
//  GameManager+Ship.swift
//  Defender
//
//  Created by Jonathan French on 1.12.26.
//

import Foundation
import SwiftUI

extension GameManager {
    
    func fire() {
        if let ship {
            let beamLength = metrics!.width * 0.25
            
            lasers.append(
                LaserShot(
                    worldX: ship.position.x + cameraOffsetX,
                    y: ship.position.y + 4,
                    direction: facingRight ? 1 : -1,
                    beamLength: beamLength
                )
            )
        }
    }
    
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
        explosionActive = true
        ship.flash.start()
        
        explosionArray.add(type: .all,time: .long,eSize: .large, worldPosition: ship.position, particles: 120, color: .blue, metrics: metrics!)

        return
        
        //explosions are now handled seperately.
        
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
    
    //Is the ship collecting a humanoid
    
    func checkShipHumanoid(){
        if let ship {
            if ship.humanoid == nil && ship.position.y < 320 {
                for humanoid in humanoidArray.humanoids where humanoid.state == .falling {
                    if ship.circlesIntersect(center: humanoid.position, diameter: 8) {
                        print("pickup humanoid at \(humanoid.worldPosition)")
                        humanoid.state = .caught
                        addScore(score: 500, pos: CGPoint(x:humanoid.position.x + 16,y:humanoid.position.y))
                        ship.humanoid = humanoid
                        return
                    }
                }
            }
            
            else if let h = ship.humanoid {
                let worldPosition = CGPoint(
                    x: playerWorldX,
                    y: ship.position.y + 18
                )
                h.updateWorldPosition(worldPos: worldPosition)
                
                if ship.position.y > 280 {
                    print("drop humanoid at \(h.worldPosition)")
                    h.state = .landed
                    addScore(score: 500, pos: CGPoint(x:ship.position.x + 16,y:ship.position.y))
                    ship.humanoid = nil
                }
            }
        }
    }
    
    func checkSmartBomb() {
        guard smartBombActive else { return }

        let left = metrics!.width * 0.2
        let right = metrics!.width * 0.8

        // Example for each enemy array
        for humanoid in humanoidArray.humanoids {
            if humanoid.position.x >= left &&
               humanoid.position.x <= right {
                explode(humanoid: humanoid)
            }
        }

        for lander in landerArray.landers {
            if lander.position.x >= left &&
               lander.position.x <= right {
                explode(lander: lander)
            }
        }

        for mutant in mutantArray.mutants {
            if mutant.position.x >= left &&
               mutant.position.x <= right {
                explode(mutant: mutant)
            }
        }
    }
    
    func explode(humanoid:Humanoid){
        humanoid.flash.start()
        explosionArray.add(type: .top,time: .short,eSize: .small, worldPosition: humanoid.worldPosition, particles: 60, color: .white, metrics: metrics!)

    }
    
    func explode(lander:Lander){
        lander.flash.start()
        explosionArray.add(type: .all,time: .medium,eSize: .large, worldPosition: lander.worldPosition, particles: 90, color: .red, metrics: metrics!)
        score += 50
    }

    func explode(mutant:Mutant){
        mutant.flash.start()
        explosionArray.add(type: .all,time: .medium,eSize: .large, worldPosition: mutant.worldPosition, particles: 90, color: .blue, metrics: metrics!)
        score += 150
    }
    
    func explode(baiter:Baiter){
        baiter.flash.start()
        explosionArray.add(type: .all,time: .medium,eSize: .large, worldPosition: baiter.worldPosition, particles: 90, color: .yellow, metrics: metrics!)
        score += 200
    }
}
