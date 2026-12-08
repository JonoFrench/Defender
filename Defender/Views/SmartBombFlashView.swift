//
//  SmartBombFlashView.swift
//  Defender
//
//  Created by Jonathan French on 5.12.26.
//

import SwiftUI

struct SmartBombFlashView: View {

//    @Environment(GameManager.self) var manager
    @EnvironmentObject var manager: GameManager

    var body: some View {
        Color(
            manager.smartBombFlashWhite ? .white : .black
        )
        .opacity(manager.smartBombActive ? flashOpacity : 0)
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }

    private var flashOpacity: Double {
        let progress = manager.smartBombElapsed / manager.smartBombDuration

        // Strong initial flash, gradually reducing intensity.
        return 0.85 * (1 - min(progress, 1) * 0.65)
    }
}
