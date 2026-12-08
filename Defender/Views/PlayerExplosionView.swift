//
//  PlayerExplosionView.swift
//  Defender
//
//  Created by Jonathan French on 1.12.26.
//

import Foundation
import SwiftUI

struct PlayerExplosionView: View {

//    @Environment(GameManager.self) var manager
    @EnvironmentObject var manager: GameManager

    private let colours: [Color] = [
        .white,
        .yellow,
        .orange,
        .red,
        .pink,
        .purple,
        .blue,
        .cyan,
        .white,
        .yellow,
        .orange,
        .red,
        .clear,
        .clear,
        .clear
    ]

    var body: some View {
        Canvas { context, size in

            guard manager.explosionActive else { return }
            let progress = manager.explosionElapsed / manager.explosionDuration
            let alpha = 1.0 - min(progress, 1.0)
            let colour = colours[
                min(manager.explosionColourIndex, colours.count - 1)
            ]

            for particle in manager.explosionParticles {

                let rect = CGRect(
                    x: particle.x,
                    y: particle.y,
                    width: 4,
                    height: 4
                )

                context.fill(
                    Path(rect),
                    with: .color(colour.opacity(alpha))
                )
            }
        }
        .allowsHitTesting(false)
    }
}
