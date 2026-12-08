//
//  SwiftUISprite.swift
//  Deefender
//
//  Created by Jonathan French on 26.04.26.
//

import Foundation
import SwiftUI
import Combine

class SwiftUISprite:ObservableObject {
///Lifecycle
    var id = UUID()
    var delete = false
    var metrics:LayoutMetrics?

///Size, location and image.
    @Published
    var position = CGPoint()
    @Published
    var frameSize: CGSize = CGSize()
    @Published
    var currentFrame:UIImage = UIImage()
    @Published var flash = SpriteFlash()

/// Animation
    var frames: [UIImage] = []
    var animateCounter: Int = 0
    var currentAnimationFrame: Int = 0
    var animationSpeed: Int = 0
///Movement
    var moveDistance:CGFloat = 0.0
    var moveCounter: Int = 0
    var moveSpeed: Int = 0
    var direction: Direction = .stop
    
    init(position:CGPoint, frameSize: CGSize,metrics:LayoutMetrics) {
        self.frameSize = frameSize
        self.position = position
        self.metrics = metrics
        animateCounter = 0
        moveCounter = 0
        currentAnimationFrame = 0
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
    
    ///Collision Testing
    func circlesIntersect(center: CGPoint, diameter: CGFloat) -> Bool {
        let radius1 = diameter / 2
        let radius2 = self.frameSize.width / 2 / 2
        let distanceX = self.position.x - center.x
        let distanceY = self.position.y - center.y
        let distanceSquared = distanceX * distanceX + distanceY * distanceY
        let radiusSum = radius1 + radius2
        let radiusSumSquared = radiusSum * radiusSum
        return distanceSquared <= radiusSumSquared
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
}
