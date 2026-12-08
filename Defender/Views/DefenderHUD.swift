//
//  DefenderHUD.swift
//  Defender
//
//  Created by Jonathan French on 30.11.26.
//

import SwiftUI


struct DefenderHUD: View {

//    @Environment(GameManager.self) var manager
    @EnvironmentObject var manager: GameManager
    @Environment(\.layoutMetrics) private var metrics

    @AppStorage("defenderHighScore") private var highScore = 0

    private func formattedScore(_ score: Int) -> String {
        String(format: "%05d", score)
    }

    var body: some View {
        let spacing: CGFloat = 0
        let availableWidth = metrics.width - 20 - (spacing * 2)
        let sideWidth = availableWidth / 4.5
            HStack(spacing: spacing) {

                HUDPanel {
                    VStack(alignment: .trailing, spacing: 4) {
                        LivesView()
                            .frame(maxWidth: .infinity, alignment: .trailing)
                        HStack {
                            Text(String(format: "%06d", manager.score))
                                .foregroundStyle(.purple)
                                .font(.custom("Defender", size: 18))
                            BombsView()
                        }
                    }
                }.frame(width: sideWidth)

                HUDPanel {
                    RadarView(humanoidArray: manager.humanoidArray, landerArray: manager.landerArray, mutantArray: manager.mutantArray)
                }
                .frame(width: sideWidth * 2.5)

                HUDPanel {
                    // Lives
                    VStack(alignment: .trailing, spacing: 3) {
                        Text("MEN")
                        Text("\(manager.lives)")
                    }.foregroundStyle(.purple)
                        .font(.custom("Defender", size: 12))

                }
                .frame(width: sideWidth)

            }
            .frame(height: 75)
            .padding(.horizontal, 10)
            .background(.black)

        }
//        .foregroundStyle(.green)
//        .padding(.horizontal, 18)
//        .padding(.top, 12)
//        .padding(.bottom, 8)
//        .onChange(of: manager.score) { _, newScore in
//            if newScore > highScore {
//                highScore = newScore
//            }
//        }
//    }
}

struct HUDPanel<Content: View>: View {

    @ViewBuilder var content: Content

    var body: some View {
        content
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(2)
            .overlay {
                Rectangle()
                    .stroke(.blue, lineWidth: 2)
            }
    }
}

struct LivesView: View {

//    @Environment(GameManager.self) var manager
    @EnvironmentObject var manager: GameManager
    @Environment(\.layoutMetrics) private var metrics

    var body: some View {
        if let ship = manager.ship {
            HStack(spacing: -2) {
                ForEach(0..<min(manager.lives, 5), id: \.self) { _ in
                    Image(uiImage: ship.frames[2])
                        .resizable()
                        .scaledToFit()
                        .frame(width: 40, height: 18)
                }
            }
            .frame(maxWidth: .infinity, alignment: .trailing)
        }
    }
}

struct BombsView: View {
    @EnvironmentObject var manager: GameManager
//    @Environment(GameManager.self) var manager
    @Environment(\.layoutMetrics) private var metrics
    var body: some View {
            VStack(alignment: .center, spacing: 0) {
                ForEach(0..<manager.bombs, id: \.self) { _ in
                    Image("Bomb")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 24, height: 12)
                }
            }
        }
}
