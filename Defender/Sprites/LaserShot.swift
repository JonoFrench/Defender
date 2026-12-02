//
//  LaserShot.swift
//  Defender
//
//  Created by Jonathan French on 1.12.26.
//

import SwiftUI

struct LaserShot: Identifiable {
    let id = UUID()
    var worldX: CGFloat
    let y: CGFloat
    let direction: CGFloat
    
    var colourIndex: Int = 0
    
    let laserColours: [Color] = [
        .white,
        .cyan,
        .yellow,
        .green,
        .orange,
        .red,
        .purple
    ]
}

