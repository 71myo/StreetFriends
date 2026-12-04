//
//  LaunchView.swift
//  StreetFriends
//
//  Created by Hyojeong on 8/15/25.
//

import SwiftUI

struct LaunchView: View {
    @State private var isWiggling = false
    
    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            
            ZStack {
                Image(.imgBackground)
                    .resizable()
                    .scaledToFill()
                    .frame(width: size.width, height: size.height)
                    .clipped()
                
                LaunchAssetView(size: size, image: .effectExclamation,
                                                widthMultiplier: 0.045, xOffsetMultiplier: -0.28, yOffsetMultiplier: -0.46)
                
                LaunchAssetView(size: size, image: .imgCat1,
                                                widthMultiplier: 0.65, xOffsetMultiplier: -0.35, yOffsetMultiplier: -0.34)

                LaunchAssetView(size: size, image: .effectBrackets,
                                widthMultiplier: 0.45, xOffsetMultiplier: 0.27, yOffsetMultiplier: -0.26)

                LaunchAssetView(size: size, image: .imgCat2,
                                widthMultiplier: 0.65, xOffsetMultiplier: 0.35, yOffsetMultiplier: -0.32)
                
                LaunchAssetView(size: size, image: .imgStreetText,
                                widthMultiplier: 0.65, xOffsetMultiplier: -0.1, yOffsetMultiplier: -0.11)
                
                LaunchAssetView(size: size, image: .imgFriendsText,
                                widthMultiplier: 0.6, xOffsetMultiplier: 0.14, yOffsetMultiplier: -0.01)
                
                LaunchAssetView(size: size, image: .imgCat3,
                                                widthMultiplier: 0.48, xOffsetMultiplier: -0.25, yOffsetMultiplier: 0.02,
                                                isWiggling: isWiggling)
                
                LaunchAssetView(size: size, image: .effectZz,
                                widthMultiplier: 0.07, xOffsetMultiplier: -0.4, yOffsetMultiplier: 0.09)
                
                LaunchAssetView(size: size, image: .imgCat4,
                                widthMultiplier: 0.6, xOffsetMultiplier: -0.33, yOffsetMultiplier: 0.31)
                
                LaunchAssetView(size: size, image: .effectWave,
                                widthMultiplier: 0.1, xOffsetMultiplier: -0.03, yOffsetMultiplier: 0.36)
                
                LaunchAssetView(size: size, image: .imgCat5,
                                widthMultiplier: 0.77, xOffsetMultiplier: 0.27, yOffsetMultiplier: 0.4)
            } //: ZSTACK
        } //: GEOMETRY
        .ignoresSafeArea()
        .accessibilityHidden(true)
        .onAppear {
            isWiggling = true
        }
    }
}

#Preview {
    LaunchView()
}
