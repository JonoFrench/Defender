//
//  GameConstants.swift
//  Deefender
//
//  Created by Jonathan French on 26.04.26.
//

import Foundation
import CoreGraphics

protocol Animatable {
    func animate()
    func setImages()
}

protocol Moveable {
    func move()
    func setImages()
}

protocol Arrayable {
    func move(dt:TimeInterval)
    func remove(id:UUID)
    func add(position: CGPoint,metrics:LayoutMetrics)
    func reset()
}


public enum GameState {
    case intro,playing,gameover
}

public enum Direction {
    case left,right,up,down,stop
}

public enum GameConstants {
    
    public enum Game {
        public static let Lives = 3
    }
    
    public enum Position {
        public static let shipY = 140.0
        public static let shortShipY = 100.0
    }
    
    public enum Time {
        public static let Sprite = 0.5
    }
    ///Higher speed = slower
    public enum Speed {
        public static let Sprite = 2
    }
    
    public enum Animation {
        public static let Sprite = 2
    }

    public enum Distance {
        public static let Sprite = 1.0
    }

    public enum Size {
        public static let Ship = CGSize(width: 48, height: 24)
        public static let Pod = CGSize(width: 32, height: 32)
        public static let Lander = CGSize(width: 36, height: 36)
        public static let Mutant = CGSize(width: 24, height: 12)
        public static let Baiter = CGSize(width: 48, height: 24)
        public static let Humanoid = CGSize(width: 16, height: 32)
        public static let Bomber = CGSize(width: 32, height: 32)
        public static let Swarmer = CGSize(width: 20, height: 20)

    }
    
    public enum Text {
        public static let Start = "TAP TO START"
        public static let IntroHead = "Defender"
        public static let GameOver = "Game Over"
    }
    
    public enum TextSize {
        public static let Start:CGFloat = 14
        public static let IntroHead:CGFloat = 28
        public static let GameOverHead:CGFloat = 36
    }
    
    public enum Delay {
        public static let Start = 3.5
        public static let GameOver = 5.0
    }
    
    public enum Score {
        public static let Sprite = 100
        public static let AsteroidPoints = 150
        public static let MinePoints = 75
    }
}
