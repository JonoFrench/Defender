//
//  GameManager+Mutants.swift
//  Defender
//
//  Created by Jonathan French on 11.12.26.
//

import Foundation
import SwiftUI

extension GameManager {
    
    func updateMutants(dt: CGFloat) {
        let shipWorldPosition = CGPoint(
            x: playerWorldX,
            y: ship!.position.y
        )
        mutantArray.updatePositions(
            deltaTime: dt,
            wrappedCameraOffsetX: wrappedCameraOffsetX,
            target: shipWorldPosition
        )

        for mutant in mutantArray.mutants {
//            switch mutant.state {
//            case .hunting:
////                    mutant.move(dt: dt)
//            default:
//                break
//            }
            if mutant.shouldFire(at: shipWorldPosition, dt: dt) {
                print("Mutant fired bullet")
                bulletArray.add(from: mutant.worldPosition, towards: shipWorldPosition, metrics: metrics!)
            }
            
        }
    }
    
    func updateBaiters(dt: CGFloat) {
        let shipWorldPosition = CGPoint(
            x: playerWorldX,
            y: ship!.position.y
        )
        baiterArray.updatePositions(
            deltaTime: dt,
            wrappedCameraOffsetX: wrappedCameraOffsetX,
            target: shipWorldPosition
        )

        for baiter in baiterArray.baiters {
            if baiter.shouldFire(at: shipWorldPosition, dt: dt) {
                print("Mutant fired bullet")
                bulletArray.add(from: baiter.worldPosition, towards: shipWorldPosition, metrics: metrics!)
            }
            
        }
    }
}
