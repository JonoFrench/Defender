//
//  SpritePhysics.swift
//  Defender
//
//  Created by Jonathan French on 2.12.26.
//


//
//  SpritePhysics.swift
//  TrumpBall
//
//  Created by Jonathan French on 27.07.26.
//

import Foundation
import CoreGraphics
import SwiftUI
import Combine

class SpritePhysics:ObservableObject {
    let id:UUID = UUID()
    @Published
    var delete = false
    var metrics:LayoutMetrics?
    @Published
    var position = CGPoint.zero
    // Position in the game world
    @Published
    var worldPosition = CGPoint.zero
    var radarPosition = CGPoint.zero

//    @Published
    var frameSize: CGSize = CGSize()
    var velocity = CGVector.zero

    @Published var flash = SpriteFlash()
    //    Property    Typical Range    Effect
//    gravity    0–2000    Downward acceleration (pixels/sec²)
//    restitution    0.0–1.2    How bouncy collisions are
//    friction    0.90–1.00    How quickly velocity decays
//    mass    0.1–100    Resistance to forces and collisions
    
    var gravity: CGFloat = 600
    var restitution: CGFloat = 0.8
    var friction: CGFloat = 0.99
    var radius: CGFloat = 75 / 2
    var mass: CGFloat = 1
    var rotation: CGFloat = 0       // radians
    @Published
    var currentFrame:UIImage = UIImage()

/// Animation
    var frames: [UIImage] = []
    var animateCounter: Int = 0
    var currentAnimationFrame: Int = 0
    var animationSpeed: Int = 0
    var animationFrame = 0

    ///Firing

    var fireInterval: CGFloat = 2.0
    var fireElapsed: CGFloat = 0
    var firingRange: CGFloat = 600
    

    
    func update(dt: CGFloat) {
        
    }

    init(worldPosition:CGPoint, frameSize: CGSize,metrics:LayoutMetrics) {
        self.frameSize = frameSize
        self.worldPosition = worldPosition
        self.metrics = metrics
        animateCounter = 0
        currentAnimationFrame = 0
    }

    func updateWorldPosition(worldPos:CGPoint){
        self.worldPosition = worldPos
    }
    
    func screenPositionx(cameraOffsetX: CGFloat) {
        if let metrics {
            var x = worldPosition.x - cameraOffsetX
            if x < -metrics.worldWidth / 2 {
                x += metrics.worldWidth
            } else if x > metrics.worldWidth / 2 {
                x -= metrics.worldWidth
            }
            position = CGPoint(x: x, y: worldPosition.y)
        }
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
//    func radarPosition(offset:CGFloat,radarSize: CGSize) -> CGPoint{
//        if let metrics {
//            let worldWidth = metrics.worldWidth
//            let radarScale = radarSize.width / worldWidth
//
//            var x = (worldPosition.x - offset * metrics.pixelWidth) * radarScale
//
//            if x < 0 {
//                x += radarSize.width
//            } else if x >= radarSize.width {
//                x -= radarSize.width
//            }
//            // Use the same vertical mapping as the terrain radar
//            let verticalCentre = radarSize.height * 0.9
//            let y = verticalCentre +
//            (worldPosition.y - 224) * 0.25
//            
//            return CGPoint(x: x, y: y)
//        }
//        return .zero
//    }
    
    func radarPosition(
        offset: CGFloat,
        screenLeftOnRadar: CGFloat,
        radarSize: CGSize
    ) -> CGPoint {

        guard let metrics else { return .zero }

        let radarScale = radarSize.width / metrics.worldWidth
        let cameraWorldX = offset * metrics.pixelWidth

//        var x = markerX + (worldPosition.x - cameraWorldX) * radarScale

        var x = screenLeftOnRadar
            + (worldPosition.x - cameraWorldX) * radarScale
        
        x = x.truncatingRemainder(dividingBy: radarSize.width)

        if x < 0 {
            x += radarSize.width
        }
        return CGPoint(x: x, y: 0)
//        return CGPoint(
//            x: x,
//            y: radarSize.height * 0.9 + (worldPosition.y - 224) * 0.25
//        )
    }
    
    func shouldFire(at target: CGPoint, dt: CGFloat) -> Bool {
        fireElapsed += dt

        let dx = abs(target.x - worldPosition.x)
        let distanceX = min(dx, 2048 - dx)

        guard distanceX < firingRange else { return false }
        guard fireElapsed >= fireInterval else { return false }

        fireElapsed = 0
        return true
    }
    
    
    func checkCollide(with rect: CGRect) {
        let closestX = min(max(position.x, rect.minX), rect.maxX)
        let closestY = min(max(position.y, rect.minY), rect.maxY)

        let closest = CGPoint(x: closestX, y: closestY)
        
        let dx = position.x - closest.x
        let dy = position.y - closest.y

        let distanceSquared = dx * dx + dy * dy
        
        if distanceSquared < radius * radius {
            // Hit
            let distance = sqrt(distanceSquared)

            let nx = dx / distance
            let ny = dy / distance
            
            let overlap = radius - distance

            position.x += nx * overlap
            position.y += ny * overlap
            
            let dot =
                velocity.dx * nx +
                velocity.dy * ny
            
            velocity.dx -= 2 * dot * nx
            velocity.dy -= 2 * dot * ny
            
            velocity.dx *= restitution
            velocity.dy *= restitution
        }
    }
    
    func checkCollide(with center: CGPoint, checkRadius:CGFloat) -> Bool {
        
        let dx = center.x - position.x
        let dy = center.y - position.y
        let distanceSquared = dx * dx + dy * dy
        let radius = checkRadius //+ radius
        
        if distanceSquared <= radius * radius {
            // They intersect
            return true
        }
        return false
    }
    
    func checkStaticCollide(with center: CGPoint, checkRadius: CGFloat) -> Bool {

        let dx = center.x - position.x
        let dy = center.y - position.y

        let distanceSquared = dx * dx + dy * dy

        let combinedRadius = checkRadius + radius

        return distanceSquared <= combinedRadius * combinedRadius
    }
    
    func checkCollide(with polygon:PolygonCollider) -> Bool {
        var closest = CGPoint.zero
        var shortestDistance = CGFloat.infinity

        for i in polygon.vertices.indices {

            let start = polygon.vertices[i]
            let end = polygon.vertices[(i + 1) % polygon.vertices.count]

            let p = closestPoint(
                onLineFrom: start,
                to: end,
                point: position
            )

            let dx = position.x - p.x
            let dy = position.y - p.y

            let distance = sqrt(dx * dx + dy * dy)

            if distance < shortestDistance {
                shortestDistance = distance
                closest = p
            }
        }
        
        if shortestDistance < radius {

            let nx = (position.x - closest.x) / shortestDistance
            let ny = (position.y - closest.y) / shortestDistance

            // Push ball out
            let overlap = radius - shortestDistance

            position.x += nx * overlap
            position.y += ny * overlap


            let bounce = restitution * polygon.restitution
            // Reflect velocity
            let dot = velocity.dx * nx + velocity.dy * ny

//            velocity.dx -= 2 * dot * nx
//            velocity.dy -= 2 * dot * ny
            velocity.dx -= (1 + bounce) * dot * nx
            velocity.dy -= (1 + bounce) * dot * ny
            return true
//            velocity.dx *= polygon.restitution
//            velocity.dy *= polygon.restitution
        }
        return false
    }
    
    func closestPoint(
        onLineFrom start: CGPoint,
        to end: CGPoint,
        point: CGPoint
    ) -> CGPoint {

        let edgeX = end.x - start.x
        let edgeY = end.y - start.y

        let pointX = point.x - start.x
        let pointY = point.y - start.y

        let edgeLengthSquared = edgeX * edgeX + edgeY * edgeY

        if edgeLengthSquared == 0 {
            return start
        }

        var t = (pointX * edgeX + pointY * edgeY) / edgeLengthSquared

        t = max(0, min(1, t))

        return CGPoint(
            x: start.x + edgeX * t,
            y: start.y + edgeY * t
        )
    }
    func collide(with other: SpritePhysics) -> Bool {
        
        let dx = other.position.x - position.x
        let dy = other.position.y - position.y
        let distanceSquared = dx * dx + dy * dy
        let radius = other.radius + radius
        
        if distanceSquared <= other.radius * other.radius {
            // They intersect
            let distance = sqrt(distanceSquared)
            let nx = dx / distance
            let ny = dy / distance
            
            let overlap = radius - distance
            
            position.x -= nx * overlap * 0.5
            position.y -= ny * overlap * 0.5

            other.position.x += nx * overlap * 0.5
            other.position.y += ny * overlap * 0.5
            
            let rvx = velocity.dx - 0
            let rvy = velocity.dy - 0
            let velocityAlongNormal = rvx * nx + rvy * ny
            
            if velocityAlongNormal > 0 {
                return true
            }
            
            let e = min(restitution, 0)
            
            let j = -(1 + e) * velocityAlongNormal /
            (1 / mass + 1 / other.mass)
            
            let impulseX = j * nx
            let impulseY = j * ny
            
            velocity.dx -= impulseX / mass
            velocity.dy -= impulseY / mass

            other.velocity.dx += impulseX / other.mass
            other.velocity.dy += impulseY / other.mass
            
            return true
        }
        return false
    }
    
//    stiffness
//    5 = soft elastic
//    20 = normal spring
//    100 = very stiff
 
//    damping
//    0 = oscillates forever
//    2 = slowly settles
//    8 = quickly settles
//    20 = overdamped (no bounce)
//
    
    func applySpring(
        anchor: CGPoint,
        restLength: CGFloat,
        stiffness: CGFloat,
        damping: CGFloat,
        dt: CGFloat
    ) {

        // Vector from anchor to ball
        let dx = position.x - anchor.x
        let dy = position.y - anchor.y

        let distance = sqrt(dx * dx + dy * dy)

        guard distance > 0.0001 else { return }

        // Unit vector
        let nx = dx / distance
        let ny = dy / distance

        // Hooke's Law
        let extensionAmount = distance - restLength
        let springForce = -stiffness * extensionAmount

        // Damping along the spring direction
        let velocityAlongSpring =
            velocity.dx * nx +
            velocity.dy * ny

        let dampingForce = -damping * velocityAlongSpring

        let force = springForce + dampingForce

        // Apply acceleration (mass = 1)
        velocity.dx += force * nx * dt
        velocity.dy += force * ny * dt
    }

    func isNearlyAtRest() -> Bool {

        let speed = hypot(velocity.dx, velocity.dy)

        return speed < 10
    }
    
    struct FlashingSpriteImage: View {

        let image: UIImage
        let isWhite: Bool

        var body: some View {
            ZStack {
                Image(uiImage: image)
                    .resizable()
                    .opacity(isWhite ? 0 : 1)

                Image(uiImage: image)
                    .renderingMode(.template)
                    .resizable()
                    .foregroundStyle(.white)
                    .opacity(isWhite ? 1 : 0)
            }
        }
    }
    ///Get Image from sprite sheet - horizontal
    ///
    func getTile(name:String,xPos:Int,width:Int,height:Int) -> UIImage? {
        guard let image = UIImage(named: name) else { return nil }
        let rect = CGRect(x: xPos * width, y: 0, width: width, height: height)
        guard let cgImage = image.cgImage?.cropping(to: rect) else { return nil }
        return UIImage(cgImage: cgImage, scale: image.scale, orientation: image.imageOrientation)
    }

    ///Get Image from sprite sheet - vertical
    ///
    func getTile(name:String,yPos:Int,width:Int,height:Int) -> UIImage? {
        guard let image = UIImage(named: name) else { return nil }
        let rect = CGRect(x: 0, y: yPos * height, width: width, height: height)
        guard let cgImage = image.cgImage?.cropping(to: rect) else { return nil }
        return UIImage(cgImage: cgImage, scale: image.scale, orientation: image.imageOrientation)
    }
}
