//
//  ContentView.swift
//  Deefender
//
//  Created by Jonathan French on 26.04.26.
//

import SwiftUI

struct ContentView: View {
//    @Environment(GameManager.self) var manager
    @EnvironmentObject var manager: GameManager
    var body: some View {
        GeometryReader { geo in
            let metrics = LayoutMetrics(size: geo.size, safeArea: geo.safeAreaInsets)
            ZStack {
                if manager.gameState == .intro {
                    IntroView()
                } else  { // if manager.gameState == .playing
                    PlayView(humanoidArray: manager.humanoidArray, landerArray: manager.landerArray, mutantArray: manager.mutantArray,baiterArray: manager.baiterArray)
                    
                }
//                else if manager.gameState == .gameover {
//                    GameOverView()
//                }
            }.environment(\.layoutMetrics, metrics)
                .onAppear {
                    manager.metrics = metrics
                    print("Metrics \(metrics)")
                }
        }.background(Color(.black))
            .ignoresSafeArea()
            .statusBar(hidden: true)
    }
}

