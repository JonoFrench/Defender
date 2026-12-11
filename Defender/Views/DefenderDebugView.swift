//
//  DefenderDebugView.swift
//  Defender
//
//  Created by Jonathan French on 30.11.26.
//

import SwiftUI

struct DefenderDebugView: View {

    @EnvironmentObject var manager: GameManager
//    @Environment(GameManager.self) var manager
    var body: some View {

        VStack(alignment: .trailing, spacing: 5) {

            Text("DEBUG")
                .foregroundStyle(.yellow)

//            Text("PITCH: \(manager.motion.pitch, specifier: "%.3f")")
//            Text("ROLL: \(manager.motion.roll, specifier: "%.3f")")

            Text("SHIP Y: \(manager.ship!.position.y)")
            Text("SPEED: \(manager.terrainSpeed, specifier: "%.2f")")

            Text("OFFSET: \(manager.worldOffset, specifier: "%.2f")")

        }
        .font(.system(size: 11, weight: .medium, design: .monospaced))
        .foregroundStyle(.green)
        .padding(10)
        .background(.black.opacity(0.8))
        .overlay {
            RoundedRectangle(cornerRadius: 5)
                .stroke(.green.opacity(0.5), lineWidth: 1)
        }
    }
}
