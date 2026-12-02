//
//  PlayView.swift
//  Deefender
//
//  Created by Jonathan French on 26.04.26.
//

import SwiftUI

struct PlayView: View {

    @StateObject private var motion = MotionManager()
    @Environment(GameManager.self) var manager

    var body: some View {
        ZStack(alignment: .topLeading) {
            Color.black
            StarfieldView()
            VStack(spacing: 0) {

                DefenderHUD()
                    .frame(height: 75)
                TerrainView()
                    .frame(height: 300)
                    .zIndex(1)
            }
            if let ship = manager.ship {
                PlayerExplosionView()
                    .zIndex(20)
                ShipView(ship: ship).zIndex(10)
            }
            
//            ForEach(manager.lasers, id: \.id) { laser in
                LaserView()
//            }

//            DefenderDebugView()
//                .padding(10)
//            
//                .background(.black)
//                .preferredColorScheme(.dark)
        }.gesture(
            TapGesture(count: 2)
                .onEnded {
                    // Double tap
                    manager.startShipExplosion()
                }
                .exclusively(before: TapGesture()
                    .onEnded {
                        manager.fire()
                        // Single tap
                    }
                )
        )
        
        
        
//        .onTapGesture {
//            print("Fire!")
//            manager.fire()
//            
////            guard reload else {return}
////            if let player = manager.player {
////                guard !player.exploding else {
////                    reload = true
////                    return}
////                manager.playerFire()
////                self.reload = false
////                Task { @MainActor in
////                    try? await Task.sleep(for: .seconds(GameConstants.Time.PlayerFire))
////                    reload = true
////                }
//            }
    }
}
