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
//import Observation
import CoreMotion

//@Observable
class GameManager:ObservableObject {
    var metrics:LayoutMetrics?
    @Published
    var gameState:GameState = .intro
    var lives:Int = GameConstants.Game.Lives
    var bombs = 3
    @Published
    var score: Int = 0
    var scores:[UIImage] = []
    var scorePos: CGPoint = .zero
    var showScore = false
    let randomChance: (Int) -> Bool = { probability in
        Int.random(in: 0...100) < probability
    }
    let yesno: (Bool) -> String = { b in b ? "Yes" : "No" }
    //Players
    @Published
    var ship:Ship?
    
    @Published
    private(set) var humanoidArray: HumanoidArray = HumanoidArray()
    @Published
    private(set) var mutantArray: MutantArray = MutantArray()
    @Published
    private(set) var landerArray: LanderArray = LanderArray()
    @Published
    private(set) var explosionArray: ExplosionArray = ExplosionArray()
    @Published
    private(set) var bulletArray: BulletArray = BulletArray()
    @Published
    private(set) var baiterArray: BaiterArray = BaiterArray()

    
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
    
    @Published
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
    @Published
    var cameraOffsetX: CGFloat = 0
    var terrainSpeed: CGFloat = 0
    
    var wrappedCameraOffsetX: CGFloat {
        cameraOffsetX.truncatingRemainder(dividingBy: metrics!.worldWidth)
    }
    
    var accelerationScale: CGFloat = 1000
    var maxSpeed: CGFloat = 300
    var damping: CGFloat = 0.985
    
    var deadZone: Double = 0.025
    var tiltSensitivity: Double = 0.30
    
    //Ship Firing
    @Published
    var lasers:[LaserShot] = []
    let laserSpeed: CGFloat = 900 // points per second
    
    //Ship Exploding
    
    @Published
    var explosionParticles: [ExplosionParticle] = []
    @Published
    var explosionColourIndex = 0
    var explosionFrameCount = 0
    var explosionActive = false
    var explosionElapsed: CGFloat = 0
    let explosionDuration: CGFloat = 3.0
    
    //Smart Bomb
    var smartBombActive = false
    var smartBombElapsed: CGFloat = 0
    var smartBombDuration: CGFloat = 1.2
    @Published
    var smartBombFlashWhite = true
    
    //Scoring
    var scoreView:UIImage?
    
    init() {
        
        ServiceLocator.shared.register(service: humanoidArray)
        
        ///Here we go, lets have a nice DisplayLink to update our model with the screen refresh.
        let displayLink:CADisplayLink = CADisplayLink(target: self, selector: #selector(refreshModel))
        displayLink.add(to: .main, forMode:.common)
        loadScores()
    }
    
    ///Start the game, make sure everything is set to go in here.
    func start() {
        metrics!.setWorld(terrain: altitudes, altitudes: altitudes.count, pixelWidth: 2.0)
        if let metrics {
            lives = 3
            bombs = 3
            playerWorldX = metrics.width * 0.25
            maxOffset = metrics.height  - 100
            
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
            landerArray.spawn(metrics: metrics, worldWidth: worldWidth)
            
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
            playerMotion()
            updateCharacters()
            checkShipHumanoid()
            checkLanderHumanoids()
            checkLasers()
            checkBullets()
        }
    }
    
    func updateCharacters(){
        humanoidArray.updatePositions(deltaTime: dt,wrappedCameraOffsetX: wrappedCameraOffsetX)
        updateLanders(dt: dt)
        updateMutants(dt: dt)
        updateBaiters(dt: dt)
        updateExplosions(dt: dt)
    }
    
    func updateExplosions(dt: CGFloat) {
        explosionArray.updatePositions(
            deltaTime: dt,
            wrappedCameraOffsetX: wrappedCameraOffsetX
        )
    }
    
    func playerMotion() {
        guard let data = motion.motionManager.deviceMotion else { return }
        update(with: data)
        updateHorizontalMovement(
            pitch: pitchValue,
            deltaTime: dt
        )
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
            } else if movePos < 0 {
                movePos = 0
                velocity *= 0 // -0.6
            }
            ship.setPosition(yPos: movePos)
            ship.updateThrust()
            if explosionActive {
                //updateShipExplosion(deltaTime: dt)
                ship.flash.update(dt: dt)
                if ship.flash.isFinished {
                    explosionActive = false
                    lives -= 1
                    if lives == 0 {
                        gameOver()
                    }
                }
            }
            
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
    

    func updateHorizontalMovement(
        pitch: Double,
        deltaTime dt: CGFloat    ) {
            guard let ship, let metrics else { return }
            guard dt > 0 else { return }
            
            let input = CGFloat(max(-1, min(1, pitch / 0.30)))
            
            // Activate thrust when the player is steering
            ship.setThrust(active: abs(input) > 0.1)
            
            // Face the direction we're actually travelling
            // Direction thresholds
            let directionThreshold: CGFloat = 0.18
            
            if input > directionThreshold {
                facingRight = true
                ship.directionImage(direction: .right)
            } else if input < -directionThreshold {
                facingRight = false
                ship.directionImage(direction: .left)
            }
            
            // Preferred ship position on screen
            targetShipX = facingRight
            ? metrics.width * 0.25
            : metrics.width * 0.75
            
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
            worldOffset += cameraMovement / metrics.pixelWidth
            
            let worldWidth = CGFloat(altitudes.count)
            
            worldOffset = worldOffset.truncatingRemainder(dividingBy: worldWidth)
            
            if worldOffset < 0 {
                worldOffset += worldWidth
            }
            
            // Update ship screen position
            ship.position.x = playerWorldX - cameraOffsetX
            
            // Smart bombing
            updateSmartBomb(dt: dt)
            //        print(
            //            "Velocity:", horizontalVelocity,
            //            "Camera:", cameraOffsetX,
            //            "Terrain:", worldOffset
            //        )
        }
    
    
    func moveLasers() {
        
        for index in lasers.indices {
            
            lasers[index].colourIndex =
            (lasers[index].colourIndex + 1) %
            lasers[index].laserColours.count
            
            if lasers[index].isAbsorbing {
                
                lasers[index].absorptionDistance += laserSpeed * dt
                
            } else {
                
                lasers[index].worldX +=
                lasers[index].direction * laserSpeed * dt
                
                let screenTip = lasers[index].screenTip(
                    cameraOffsetX: cameraOffsetX
                )
                
                if screenTip.x < 0 || screenTip.x > metrics!.width {
                    lasers[index].startAbsorbing(
                        at: lasers[index].beamLength
                    )
                }
            }
        }
        
        lasers.removeAll {
            $0.isAbsorbing &&
            $0.absorptionDistance >= $0.absorptionLength
        }
    }
    
    func checkBullets(){
        bulletArray.move(deltaTime: dt, wrappedCameraOffsetX: wrappedCameraOffsetX)
//        for bullet in bulletArray.bullets {
//            bullet.move(dt: dt, wrappedCameraOffsetX: wrappedCameraOffsetX)
//        }
    }
    
    func checkLasers(){
        moveLasers()
        for index in lasers.indices {
            for humanoid in humanoidArray.humanoids {
                if lasers[index].checkCollision(
                    with: humanoid.position,
                    cameraOffsetX: cameraOffsetX
                ) && humanoid.state == .falling {
                    let distanceToTarget = abs(humanoid.worldPosition.x - lasers[index].worldX)
                    lasers[index].startAbsorbing(at: distanceToTarget)
                    explode(humanoid: humanoid)
//                    //humanoid.startExplosion()
//                    humanoid.flash.start()
//                    explosionArray.add(type: .top,time: .short,eSize: .small, worldPosition: humanoid.worldPosition, particles: 60, color: .white, metrics: metrics!)
//
                }
            }
            
            for lander in landerArray.landers {
                if lasers[index].checkCollision(with: lander.position,cameraOffsetX: cameraOffsetX) {
                    let distanceToTarget = abs(lander.worldPosition.x - lasers[index].worldX)
                    lasers[index].startAbsorbing(at: distanceToTarget)
                    if lander.state != .exploding {
                        if let h = lander.humanoid {
                            h.state = .falling
                        }
                        explode(lander: lander)
                    }
                }
            }
            
            for mutant in mutantArray.mutants {
                if lasers[index].checkCollision(with: mutant.position,cameraOffsetX: cameraOffsetX) {
                    let distanceToTarget = abs(mutant.worldPosition.x - lasers[index].worldX)
                    lasers[index].startAbsorbing(at: distanceToTarget)
                    if mutant.state != .exploding {
                        explode(mutant: mutant)
                    }
                }
            }
            
            for mutant in mutantArray.mutants {
                if lasers[index].checkCollision(with: mutant.position,cameraOffsetX: cameraOffsetX) {
                    let distanceToTarget = abs(mutant.worldPosition.x - lasers[index].worldX)
                    lasers[index].startAbsorbing(at: distanceToTarget)
                    if mutant.state != .exploding {
                        explode(mutant: mutant)
                    }
                }
            }
        }
    }
    
    func startSmartBomb() {
        guard !smartBombActive else { return }
        guard bombs > 0 else { return }
        bombs -= 1
        smartBombActive = true
        smartBombElapsed = 0
        smartBombFlashWhite = true
        checkSmartBomb()
    }
    
    func updateSmartBomb(dt: CGFloat) {
        guard smartBombActive else { return }
        
        smartBombElapsed += dt
        
        if smartBombElapsed >= smartBombDuration {
            smartBombActive = false
            return
        }
        
        // Flash intervals get progressively shorter.
        let progress = smartBombElapsed / smartBombDuration
        
        let interval = 0.16 * (1 - progress * 0.85)
        
        let phase = Int(smartBombElapsed / interval)
        
        smartBombFlashWhite = phase.isMultiple(of: 2)
    }
    
    func addScore(score:Int, pos: CGPoint) {
        self.score += score
        let i = score == 250 ? 0 : 1
        self.scoreView = scores[i]
        self.scorePos =  pos
        showScore = true
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(1))
            showScore = false
        }
    }
    
    func loadScores() {
        for i in 0..<2 {
            scores.append(getTile(name: "Scores", xPos: i,width: 48,height: 32)!)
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
    
}
