//
//  Sprite.swift
//  Deefender
//
//  Created by Jonathan French on 26.04.26.
//

import Foundation
import Combine
import CoreGraphics

final class Ship: SwiftUISprite, Moveable, Animatable {

    // MARK: - Thrust

    private let thrustPatternCount = 32
    private let thrustColumns = 5
    private let thrustRows = 3

    private(set) var thrustPatterns: [[Bool]] = []
    @Published private(set) var thrustPatternIndex = 0
    private var thrustFrameCount = 0

    var thrustActive = false
    
    // Other stuff
    
    var humanoid:Humanoid?

    // MARK: - Init

    init(position: CGPoint, metrics: LayoutMetrics) {

        super.init(
            position: position,
            frameSize: GameConstants.Size.Ship,
            metrics: metrics
        )

        setImages()
        createThrustPatterns()

        animationSpeed = GameConstants.Animation.Sprite
        moveSpeed = GameConstants.Speed.Sprite
        moveDistance = GameConstants.Distance.Sprite

        currentFrame = frames[0]
        direction = .right
    }

    // MARK: - Thrust patterns

    private func createThrustPatterns() {

        thrustPatterns = (0..<thrustPatternCount).map { _ in
            (0..<(thrustColumns * thrustRows)).map { _ in
                Bool.random()
            }
        }
    }

    func updateThrust() {

        guard thrustActive else { return }

        thrustFrameCount += 1

        if thrustFrameCount >= 4 {
            thrustFrameCount = 0
            thrustPatternIndex = (thrustPatternIndex + 1) % thrustPatternCount
        }
    }

    func setThrust(active: Bool) {

        if active && !thrustActive {
            thrustFrameCount = 0
            thrustPatternIndex = 0
        }

        thrustActive = active
    }
    
    // MARK: - Movement

    func move() {

    }
    
    func directionImage(direction:Direction){
        currentFrame = direction == .right ? frames[0] : frames[1]
    }

    func setMoveSpeed(speed: Int) {
        moveCounter = 0
        moveSpeed = speed
    }

    func setPosition(yPos: CGFloat) {
        self.position.y = yPos
    }

    func setPosition(xPos: CGFloat) {
        self.position.x = xPos
    }

    func setMoveDistance(distance: Double) {
        moveDistance = distance
    }

    // MARK: - Animation

    func setAnimateSpeed(speed: Int) {
        animateCounter = 0
        currentAnimationFrame = 0
        animationSpeed = speed
    }

    func animate() {

        animateCounter += 1

        if animateCounter == animationSpeed {
            animateCounter = 0
        }
    }

    // MARK: - Images

    func setImages() {

        for i in 0..<3 {
            frames.append(
                getTile(name: "Ship", xPos: i, width: 64, height: 32)!
            )
        }
    }
    
    func radarPosition(
        offset: CGFloat,
        screenLeftOnRadar: CGFloat,
        radarSize: CGSize,
        worldPositionX: CGFloat
    ) -> CGPoint {

        guard let metrics else { return .zero }

        let radarScale = radarSize.width / metrics.worldWidth
        let cameraWorldX = offset * metrics.pixelWidth

        var x = screenLeftOnRadar
            + (worldPositionX - cameraWorldX) * radarScale
        
        x = x.truncatingRemainder(dividingBy: radarSize.width)

        if x < 0 {
            x += radarSize.width
        }
        return CGPoint(x: x, y: 0)
    }
}


