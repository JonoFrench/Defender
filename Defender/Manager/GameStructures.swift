//
//  GameStructures.swift
//  Defender
//
//  Created by Jonathan French on 1.12.26.
//

import Foundation
import SwiftUI

struct ExplosionParticle: Identifiable {
    let id = UUID()

    var x: CGFloat
    var y: CGFloat

    var velocityX: CGFloat
    var velocityY: CGFloat

    var isAlive = true
}


