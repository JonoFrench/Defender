//
//  FlashingSpriteImage.swift
//  Defender
//
//  Created by Jonathan French on 5.12.26.
//

import SwiftUI

struct FlashingSpriteImage: View {

    let image: UIImage
    let isWhite: Bool

    var body: some View {
        ZStack {
            Image(uiImage: image)
                .resizable()
                .opacity(isWhite ? 0 : 1)

            Image(uiImage: image)
                .renderingMode(.template)
                .resizable()
                .foregroundStyle(.white)
                .opacity(isWhite ? 1 : 0)
        }
    }
}
