//
//  IntroView.swift
//  Deefender
//
//  Created by Jonathan French on 26.04.26.
//

import SwiftUI

struct IntroView: View {
//    @Environment(GameManager.self) var manager
    @EnvironmentObject var manager: GameManager
    @Environment(\.layoutMetrics) private var metrics
    let yesno: (Bool) -> String = { b in b ? "Yes" : "No" }
    var body: some View {
        ZStack {
            VStack {
                Image("Logo")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width:metrics.width / 2)
                Text("Screen Size \(metrics.size)")
                Text("is iPad? \(yesno(metrics.isPad))")
                Text("is small phone? \(yesno(metrics.isSmallPhone))")
                Text("is big phone? \(yesno(metrics.isLargePhone))")
                Text("is Landscape? \(yesno(metrics.isLandscape))")
                Text("UI Scale \(metrics.uiScale)")
                Button(action: {
                    manager.start()
                }) {
                    Text("Play")
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(8)
                }
            }
            .font(.custom("Defender", size: 12))
            .foregroundStyle(Color.gray)
                .multilineTextAlignment(.center)

        }.frame(width: metrics.width, height: metrics.height)
    }
}

#Preview {
    IntroView()
}
