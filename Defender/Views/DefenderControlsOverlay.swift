//
//  DefenderControlsOverlay.swift
//  Defender
//
//  Created by Jonathan French on 2.12.26.
//

import Foundation
import SwiftUI

struct DefenderControlsOverlay: View {

    let onFire: () -> Void
    let onHyperspace: () -> Void
    let onSmartBomb: () -> Void

    @Environment(\.layoutMetrics) private var metrics

    var body: some View {

        HStack(spacing: 0) {

            // Left controls
            VStack(spacing: 20) {

                controlButton(
                    title: "HYPER",
                    icon: "arrow.up.forward.and.arrow.down.backward",
                    colour: .blue,
                    action: onHyperspace
                )

                controlButton(
                    title: "SMART BOMB",
                    icon: "burst.fill",
                    colour: .yellow,
                    action: onSmartBomb
                )
            }
            .frame(width: metrics.width * 0.2)
            .frame(maxHeight: .infinity)
            .background {
                LinearGradient(
                    colors:
                        [
                            .black.opacity(0.85),
                            .black.opacity(0.55),
                            .black.opacity(0.25),
                            .black.opacity(0.10)
                        ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            }
            Spacer(minLength: 0)

            // Right control
            VStack {
                Spacer()

                controlButton(
                    title: "FIRE",
                    icon: "scope",
                    colour: .red,
                    action: onFire
                )

                Spacer()
            }
            .frame(width: metrics.width * 0.2)
            .frame(maxHeight: .infinity)
            .background {
                LinearGradient(
                    colors:
                        [
                            .black.opacity(0.10),
                            .black.opacity(0.25),
                            .black.opacity(0.55),
                            .black.opacity(0.85)
                        ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            }        }
    }

    private func controlButton(
        title: String,
        icon: String,
        colour: Color,
        action: @escaping () -> Void
    ) -> some View {

        Button(action: action) {

            VStack(spacing: 6) {

                Image(systemName: icon)
                    .font(.system(size: 26, weight: .bold))
                    .foregroundStyle(.white)

//                Text(title)
//                    .font(.custom("Defender", size: 10))
//                    .foregroundStyle(.white)
            }
            .frame(width: 80, height: 80)
            .background(colour.opacity(0.65))
            .clipShape(Circle())
            .overlay {
                Circle()
                    .stroke(colour, lineWidth: 2)
            }
        }
        .buttonStyle(.plain)
    }
}
