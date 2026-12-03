//
//  GameManager.swift
//  Deefender
//
//  Created by Jonathan French on 26.04.26.
//

import Foundation
import SwiftUI
import QuartzCore
import Combine
import Observation
import CoreMotion

@Observable
class GameManager {
    var metrics:LayoutMetrics?

    var gameState:GameState = .intro
    var lives:Int = GameConstants.Game.Lives
    var bombs = 3
    var score: Int = 0
    let randomChance: (Int) -> Bool = { probability in
        Int.random(in: 0...100) < probability
    }
    let yesno: (Bool) -> String = { b in b ? "Yes" : "No" }
    //Players
    var ship:Ship?
    private(set) var humanoidArray: HumanoidArray = HumanoidArray()

    
    var motion = MotionManager()
    var lastTimestamp:CFTimeInterval = 0
    var dt = 0.0
    // Motion
    var rollZero: Double?
    var rollValue: Double = 0
    var pitchValue:Double = 0
    var previousSign = 0
    
    var maxOffset: CGFloat = 0.0
    var movePos: CGFloat = 0
    var actualPos: CGFloat = 0
    var velocity: CGFloat = 0

    var horizontalVelocity: CGFloat = 0

    var horizontalAcceleration: CGFloat = 900
    var horizontalMaxSpeed: CGFloat = 450
    var horizontalDamping: CGFloat = 0.985

    var facingRight = true
    var targetShipX: CGFloat = 0
//    let pixelWidth: CGFloat = 2.0

    // Terrain
    let altitudes = DefenderTerrain.generate()
    //let altitudes = DefenderTerrain.generateTestTerrain()
    var terrainBaseline: CGFloat = 260
    var worldWidth:CGFloat = 0
    var playerWorldX: CGFloat = 0
    var worldOffset: CGFloat = 0
    var cameraOffsetX: CGFloat = 0
    var terrainSpeed: CGFloat = 0
    var wrappedCameraOffsetX2: CGFloat {
        let worldWidth = CGFloat(altitudes.count) * metrics!.pixelWidth

        return cameraOffsetX.truncatingRemainder(
            dividingBy: worldWidth
        )
    }
    var wrappedCameraOffsetX: CGFloat {
        cameraOffsetX.truncatingRemainder(dividingBy: metrics!.worldWidth)
    }
    
    var accelerationScale: CGFloat = 1000
    var maxSpeed: CGFloat = 300
    var damping: CGFloat = 0.985

    var deadZone: Double = 0.025
    var tiltSensitivity: Double = 0.30
    
    //Ship Firing
    var lasers:[LaserShot] = []
    
    //Ship Exploding
    
    var explosionParticles: [ExplosionParticle] = []
    var explosionColourIndex = 0
    var explosionFrameCount = 0
    var explosionActive = false
    var explosionElapsed: CGFloat = 0
    let explosionDuration: CGFloat = 3.0
    
    init() {
        ///Here we go, lets have a nice DisplayLink to update our model with the screen refresh.
        let displayLink:CADisplayLink = CADisplayLink(target: self, selector: #selector(refreshModel))
        displayLink.add(to: .main, forMode:.common)
    }
    
    ///Start the game, make sure everything is set to go in here.
    func start() {
        metrics!.setWorld(altitudes: altitudes.count, pixelWidth: 2.0)
        if let metrics {
            playerWorldX = metrics.width * 0.25
            maxOffset = metrics.height  - 60

            worldOffset = 0
            cameraOffsetX = 0
            horizontalVelocity = 0
            facingRight = true
            // Horizontal movement
            horizontalVelocity = 0
            horizontalAcceleration = 900
            horizontalMaxSpeed = 450
            facingRight = true
            worldOffset = 0
            worldWidth = CGFloat((altitudes.count)) * metrics.pixelWidth
            ship = Ship(position: CGPoint(x: playerWorldX, y: metrics.centerY), metrics: metrics)
            humanoidArray.spawn(metrics: metrics, worldWidth: worldWidth)
            motion.calibrate()

        }
        gameState = .playing
    }
    
    func gameOver() {
        gameState = .gameover
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(GameConstants.Delay.GameOver))
            gameState = .intro
        }
    }
    
    ///Reseting the game to go again.
    func reset() {
//        guard let data = motion.motionManager.deviceMotion else { return }

    }

    ///So this is called every screen refresh. So that would be about 60 times a second. This is the beating heart of the game.
    @objc func refreshModel(_ link: CADisplayLink) {
        
        if lastTimestamp == 0 {
            lastTimestamp = link.timestamp
            return
        }
        
        dt = CGFloat(link.timestamp - lastTimestamp)
        lastTimestamp = link.timestamp
        if gameState == .playing {
//Update motion
            if let metrics, let ship {
                playerMotion()
                updateHorizontalMovement(
                    pitch: pitchValue,
                    deltaTime: dt,
                    screenWidth: metrics.width
                )
                update(tilt: motion.pitch,deltaTime: dt)
                moveLasers()
                if explosionActive {
                    updateShipExplosion(deltaTime: dt)
                }
                ship.updateThrust()
                humanoidArray.updatePositions(wrappedCameraOffsetX: wrappedCameraOffsetX)
            }
        }
    }
    
    func playerMotion() {
        guard let data = motion.motionManager.deviceMotion else { return }
        update(with: data)
        if let ship {
            // Rolling i.e Up/Down
            let acceleration = CGFloat(rollValue) * 0.5
            velocity += acceleration
            velocity *= 0.98
            movePos -= velocity
            
            // BOUNDARIES
            if movePos > maxOffset {
                movePos = maxOffset
                velocity *= 0 // -0.6
            } else if movePos < 85 {
                movePos = 85
                velocity *= 0 // -0.6
            }
            ship.setPosition(yPos: movePos)
        }
    }
    func update(with motion: CMDeviceMotion) {
        let roll = motion.attitude.roll
        
        if rollZero == nil {
            rollZero = roll
        }
        
        let relativeRoll = roll - (rollZero ?? 0)
        
        // map relative roll into whatever range you want
        rollValue = relativeRoll
        pitchValue = motion.attitude.pitch
        
    }

    
    func update(tilt: Double, deltaTime dt: CGFloat) {

        guard dt > 0 else { return }

        // Normalise tilt into -1...1
        var input: CGFloat = 0

        if abs(tilt) > deadZone {

            let normalised = min(
                1.0,
                (abs(tilt) - deadZone) /
                (tiltSensitivity - deadZone)
            )

            input = CGFloat(
                copysign(normalised, tilt)
            )
        }
    }
    

    func updateHorizontalMovement(
        pitch: Double,
        deltaTime dt: CGFloat,
        screenWidth: CGFloat
    ) {
        guard let ship else { return }
        guard dt > 0 else { return }

        let input = CGFloat(max(-1, min(1, pitch / 0.30)))

        // Activate thrust when the player is steering
        ship.setThrust(active: abs(input) > 0.1)
        
        // Face the direction we're actually travelling
        if input > 0 {
            facingRight = true
        } else if input < 0 {
            facingRight = false
        }

        // Preferred ship position on screen
        targetShipX = facingRight
            ? screenWidth * 0.25
            : screenWidth * 0.75

        horizontalVelocity += input * horizontalAcceleration * dt
        
        // Damping
        horizontalVelocity *= pow(
            horizontalDamping,
            Double(dt * 60)
        )

        // Maximum speed
        horizontalVelocity = max(
            -horizontalMaxSpeed,
            min(horizontalMaxSpeed, horizontalVelocity)
        )

        
        if input != 0 && horizontalVelocity != 0 &&
            input.sign != horizontalVelocity.sign {
            horizontalVelocity *= 0.85
        }


        
        // Update actual world position
        playerWorldX += horizontalVelocity * dt

        // Desired camera position
        let desiredCameraOffset = playerWorldX - targetShipX

        // Maximum camera movement per second
        let cameraSpeed: CGFloat = 600

        let cameraDifference = desiredCameraOffset - cameraOffsetX

        let cameraMovement = max(
            -cameraSpeed * dt,
            min(cameraSpeed * dt, cameraDifference)
        )

        // Update camera
        cameraOffsetX += cameraMovement

        // Update terrain
        worldOffset += cameraMovement / metrics!.pixelWidth

        let worldWidth = CGFloat(altitudes.count)

        worldOffset = worldOffset.truncatingRemainder(dividingBy: worldWidth)

        if worldOffset < 0 {
            worldOffset += worldWidth
        }

        // Update ship screen position
        ship.position.x = playerWorldX - cameraOffsetX

        
//        print(
//            "Velocity:", horizontalVelocity,
//            "Camera:", cameraOffsetX,
//            "Terrain:", worldOffset
//        )
    }
    
//    func screenPosition(for character: SpritePhysics) -> CGPoint {
//        var x = character.worldPosition.x - cameraOffsetX
//
//        let worldWidth = CGFloat(altitudes.count) * metrics!.pixelWidth
//
//        if x < -worldWidth / 2 {
//            x += worldWidth
//        } else if x > worldWidth / 2 {
//            x -= worldWidth
//        }
//
//        return CGPoint(x: x, y: character.worldPosition.y)
//    }
    
    func fire(){
        if let ship {
            lasers.append(LaserShot(worldX: ship.position.x + cameraOffsetX, y: ship.position.y + 4, direction: facingRight ? 1 : -1))
        }
    }
    
    let laserSpeed: CGFloat = 900 // points per second
    
    func moveLasers(){
        for index in lasers.indices {
            lasers[index].colourIndex =
            (lasers[index].colourIndex + 1) % lasers[index].laserColours.count
            
            
            lasers[index].worldX += lasers[index].direction * laserSpeed * dt
        }
    }
}
