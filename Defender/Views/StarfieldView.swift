//
//  StarfieldView.swift
//  Defender
//
//  Created by Jonathan French on 1.12.26.
//

import SwiftUI

struct StarfieldView: View {

    private struct Star {
        let x: CGFloat
        let y: CGFloat
        let size: CGFloat
    }

    @State private var stars: [Star] = (0..<50).map { _ in
        Star(
            x: CGFloat.random(in: 0...1),
            y: CGFloat.random(in: 0.1...0.9),
            size: CGFloat.random(in: 1...2)
        )
    }

    var body: some View {
        Canvas { context, size in
            for star in stars {
                let rect = CGRect(
                    x: star.x * size.width,
                    y: star.y * size.height,
                    width: star.size,
                    height: star.size
                )

                context.fill(Path(rect), with: .color(.white))
            }
        }
        .background(.black)
    }
}
