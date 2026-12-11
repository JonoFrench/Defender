//
//  PlayView.swift
//  Deefender
//
//  Created by Jonathan French on 26.04.26.
//

import SwiftUI

struct PlayView: View {
    
    @StateObject private var motion = MotionManager()
//    @Environment(GameManager.self) var manager
    @EnvironmentObject var manager: GameManager
    @ObservedObject var humanoidArray:HumanoidArray
    @ObservedObject var landerArray:LanderArray
    @ObservedObject var mutantArray:MutantArray
    @ObservedObject var baiterArray:BaiterArray

    var body: some View {
        ZStack(alignment: .topLeading) {
            Color.black
            StarfieldView()
            SmartBombFlashView()
                .zIndex(50)
            VStack(spacing: 0) {
                
                DefenderHUD()
                    .frame(height: 75)
                    .zIndex(100)
                ZStack {
                    TerrainView()
                        .frame(height: 300)
                        .zIndex(1)
                    
                    
                    if manager.gameState == .playing {
                        if let ship = manager.ship {
                            PlayerExplosionView()
                                .zIndex(20)
                            ShipView(ship: ship).zIndex(10)
                        }
                        ForEach(humanoidArray.humanoids, id: \.id) { humanoid in
                            HumanoidView(humanoid: humanoid ).zIndex(8)
                        }
                        ForEach(landerArray.landers, id: \.id) { lander in
                            LanderView(lander: lander).zIndex(8.1)
                        }
                        ForEach(mutantArray.mutants, id: \.id) { mutant in
                            MutantView(mutant: mutant).zIndex(8.2)
                        }
                        ForEach(baiterArray.baiters, id: \.id) { baiter in
                            BaiterView(baiter: baiter).zIndex(8.3)
                        }
                        LaserView().zIndex(9.2)
                        ExplosionArrayView(explosionsArray: manager.explosionArray, wrappedCameraOffsetX: manager.wrappedCameraOffsetX).zIndex(9)
                        BulletArrayView(bulletArray: manager.bulletArray).zIndex(9.1)
                    }
                }
            }
            if manager.gameState == .gameover {
                GameOverView().zIndex(18)
            }
//            DefenderDebugView()
            DefenderControlsOverlay(
                onFire: {
                    manager.fire()
                },
                onHyperspace: {
                    //                    manager.hyperspace()
                    manager.startShipExplosion()
                },
                onSmartBomb: {
                    manager.startSmartBomb()
                }
            )
//            .frame(height: 300)
            .frame(maxHeight: .infinity, alignment: .top)
            .padding(.top, 75)
            .zIndex(20)
        }
        
    }
}
