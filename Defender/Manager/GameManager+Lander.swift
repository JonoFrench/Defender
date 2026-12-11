//
//  GameManager+Lander.swift
//  Defender
//
//  Created by Jonathan French on 6.12.26.
//

import Foundation
import SwiftUI

extension GameManager {
    
    func updateLanders(dt: CGFloat) {
        let shipWorldPosition = CGPoint(
            x: playerWorldX,
            y: ship!.position.y
        )
        landerArray.updatePositions(
            deltaTime: dt,
            wrappedCameraOffsetX: wrappedCameraOffsetX
        )

        for lander in landerArray.landers {
            switch lander.state {
            case .cruising:
                if !lander.selectTarget(
                    from: humanoidArray.humanoids,
                    otherLanders: landerArray.landers.filter { $0.id != lander.id }
                ) {
                    //lander.move(dt: dt)
                }
            case .approaching:
                guard let targetID = lander.targetHumanoidID,
                      let target = humanoidArray.humanoids.first(where: {
                          $0.id == targetID
                      }) else {
                    continue
                }

                lander.approach(target: target, dt: dt)
            case .descending:
                guard let targetID = lander.targetHumanoidID,
                      let target = humanoidArray.humanoids.first(where: {
                          $0.id == targetID
                      }) else {
                    continue
                }

                lander.descend(target: target, dt: dt)
            case .abducting:
                lander.abduct(dt: dt)
            case .mutating:
                mutantArray.add(position: lander.worldPosition, metrics: metrics!)
                print("Lander \(lander.id) mutating from y \(lander.position.y)")
                lander.delete = true
            default:
                break
            }
            if lander.shouldFire(at: shipWorldPosition, dt: dt) {
//                print("Lander fired bullet")
                bulletArray.add(from: lander.worldPosition, towards: shipWorldPosition, metrics: metrics!)
            }
            
        }
    }
    
    func checkLanderHumanoids() {
        for lander in landerArray.landers {

            // Pick up humanoid
            if lander.humanoid == nil,
               lander.state == .descending {

                for humanoid in humanoidArray.humanoids
                where humanoid.state == .falling || humanoid.state == .landed {

                    if lander.checkCollide(with: humanoid.position, checkRadius: 12) {
                        humanoid.state = .caught
                        lander.humanoid = humanoid
                        lander.targetHumanoidID = humanoid.id
                        lander.state = .abducting

                        print("Lander abducted humanoid")
                        break
                    }
                }
            }

            // Carry humanoid upwards
            else if let humanoid = lander.humanoid {

                let worldPosition = CGPoint(
                    x: lander.worldPosition.x,
                    y: lander.worldPosition.y + 18
                )

                humanoid.updateWorldPosition(worldPos: worldPosition)

                // Original Defender behaviour: humanoid is absorbed
                // when the Lander reaches the upper part of the screen.
                if lander.position.y < 0 {
                    humanoid.state = .dead
                    humanoid.delete = true

                    lander.humanoid = nil
                    lander.targetHumanoidID = nil
                    lander.state = .cruising
                }
            }
        }
    }
    
}
