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
                    .zIndex(100)
                ZStack {
                    TerrainView()
                        .frame(height: 300)
                        .zIndex(1)

                }
            }
            if let ship = manager.ship {
                PlayerExplosionView()
                    .zIndex(20)
                ShipView(ship: ship).zIndex(10)
            }
            ForEach(manager.humanoidArray.humanoids, id: \.id) { humanoid in
                HumanoidView(humanoid: humanoid, )
            }
            
            LaserView()
            
            DefenderControlsOverlay(
                onFire: {
                    manager.fire()
                },
                onHyperspace: {
                    //                    manager.hyperspace()
                    manager.startShipExplosion()
                },
                onSmartBomb: {
                    //                   manager.smartBomb()
                }
            )
            .frame(height: 300)
            .frame(maxHeight: .infinity, alignment: .top)
            .padding(.top, 75)
            .zIndex(20)
        }
        
    }
}
