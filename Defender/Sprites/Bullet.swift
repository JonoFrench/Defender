//
//  Bullet.swift
//  Defender
//
//  Created by Jonathan French on 9.12.26.
//

import Foundation
import SwiftUI
import Combine

final class BulletArray:ObservableObject {
    @Published
    var bullets:[Bullet] = []
    
    func remove(id:UUID) {
        if let index = bullets.firstIndex(where: {$0.id == id}) {
            bullets.remove(at: index)
        }
    }
    
    func add(from:CGPoint, towards:CGPoint, metrics: LayoutMetrics) {
        let bullet = Bullet(from: from, towards: towards, metrics: metrics)
//        print("Bullet add from \(from) towards \(towards)")
        bullets.append(bullet)
    }
    
    func reset(){
        bullets.removeAll()
    }
    
    func move(deltaTime:TimeInterval,wrappedCameraOffsetX:CGFloat) {
        for bullet in bullets {
            if bullet.delete {
                remove(id: bullet.id)
            } else {
                bullet.move(dt: deltaTime,wrappedCameraOffsetX:wrappedCameraOffsetX)
            }
        }
    }
}


final class Bullet: ObservableObject,Identifiable {
    let id = UUID()
    var metrics:LayoutMetrics?
    @Published
    var position: CGPoint = .zero
    
    var worldPosition: CGPoint
    var velocity: CGVector
    
    var speed: CGFloat = 220
    var delete = false
    var elapsed: CGFloat = 0
    let lifetime: CGFloat = 3.0
    
    init(from start: CGPoint, towards target: CGPoint, metrics: LayoutMetrics) {
        worldPosition = start
        self.metrics = metrics

        var dx = target.x - start.x
        let dy = target.y - start.y

        let worldWidth = metrics.worldWidth

        if dx > worldWidth / 2 {
            dx -= worldWidth
        } else if dx < -worldWidth / 2 {
            dx += worldWidth
        }

        let distance = max(1, hypot(dx, dy))

        velocity = CGVector(
            dx: dx / distance * speed,
            dy: dy / distance * speed
        )
    }
    
    func move(dt: CGFloat, wrappedCameraOffsetX: CGFloat) {
        guard let metrics else { return }

        elapsed += dt

        if elapsed >= lifetime {
            delete = true
            return
        }

        
        worldPosition.x += velocity.dx * dt
        worldPosition.y += velocity.dy * dt

        let worldWidth = metrics.worldWidth

        worldPosition.x = worldPosition.x.truncatingRemainder(
            dividingBy: worldWidth
        )

        if worldPosition.x < 0 {
            worldPosition.x += worldWidth
        }

        screenPosition(wrappedCameraOffsetX: wrappedCameraOffsetX)
    }
        
    func screenPosition(wrappedCameraOffsetX: CGFloat) {
        if let metrics {
            let worldWidth = metrics.worldWidth
            
            var x = worldPosition.x - wrappedCameraOffsetX
            
            if x < -worldWidth / 2 {
                x += worldWidth
            } else if x > worldWidth / 2 {
                x -= worldWidth
            }
            
            position = CGPoint(x: x, y: worldPosition.y)
        }
    }
}

struct BulletArrayView: View {
    @ObservedObject var bulletArray: BulletArray
    
    var body: some View {
        ForEach(bulletArray.bullets) { bullet in
            BulletView(bullet: bullet)
        }
    }
}


struct BulletView: View {
    @ObservedObject var bullet: Bullet
    
    var body: some View {
        ZStack {
            Circle()
                .fill(.white)
                .frame(width: 6, height: 6)
                .position(bullet.position)
        }.background(.clear)
    }
}
