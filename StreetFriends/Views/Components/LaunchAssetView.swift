//
//  LaunchAssetView.swift
//  StreetFriends
//
//  Created by Hyojeong on 8/15/25.
//

import SwiftUI

struct LaunchAssetView: View {
    // MARK: - PROPERTIES
    let size: CGSize                 // 화면 전체 크기
    let image: ImageResource
    let widthMultiplier: CGFloat
    let xOffsetMultiplier: CGFloat   // 화면 가운데에서 너비의 몇 배만큼 이동할지
    let yOffsetMultiplier: CGFloat   // 화면 가운데에서 높이의 몇 배만큼 이동할지
    var isWiggling: Bool = false     // true가 되는 순간 한 번 흔들림

    // MARK: - BODY
    var body: some View {
        Image(image)
            .resizable()
            .scaledToFit()
            .frame(width: size.width * widthMultiplier)
            .keyframeAnimator(initialValue: 0.0, trigger: isWiggling) { content, angle in
                content.rotationEffect(.degrees(angle))
            } keyframes: { _ in
                // 0도 → 오른쪽 → 왼쪽 → 오른쪽 → 0도 (약 0.9초)
                CubicKeyframe(6, duration: 0.15)
                CubicKeyframe(-6, duration: 0.3)
                CubicKeyframe(6, duration: 0.3)
                CubicKeyframe(0, duration: 0.15)
            }
            .position(
                x: size.width * (0.5 + xOffsetMultiplier),
                y: size.height * (0.5 + yOffsetMultiplier)
            )
            .accessibilityHidden(true)
    }
}

#Preview {
    GeometryReader { geometry in
        LaunchAssetView(size: geometry.size,
                        image: .imgCat1,
                        widthMultiplier: 0.5,
                        xOffsetMultiplier: 0,
                        yOffsetMultiplier: 0,
                        isWiggling: false)
    }
}
