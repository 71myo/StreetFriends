//
//  LaunchAssetView.swift
//  StreetFriends
//
//  Created by Hyojeong on 8/15/25.
//

import SwiftUI

struct LaunchAssetView: View {
    /// 가로로 어디에 붙일지
    enum HorizontalAnchor {
        case leading                 // 화면 왼쪽 끝에 붙이기
        case trailing                // 화면 오른쪽 끝에 붙이기
        case center(CGFloat)         // 화면 가운데에서 너비의 몇 배만큼 이동
    }
    
    // MARK: - PROPERTIES
    let size: CGSize                 // 화면 전체 크기
    let image: ImageResource
    let widthMultiplier: CGFloat
    let horizontal: HorizontalAnchor
    let yOffsetMultiplier: CGFloat   // 화면 가운데에서 높이의 몇 배만큼 이동할지
    var isWiggling: Bool = false     // true가 되는 순간 한 번 흔들림

    private var imageWidth: CGFloat { size.width * widthMultiplier }

    private var centerX: CGFloat {
        switch horizontal {
        case .leading:            return imageWidth / 2
        case .trailing:           return size.width - imageWidth / 2
        case .center(let offset): return size.width * (0.5 + offset)
        }
    }
    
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
                x: centerX,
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
                        horizontal: .leading,
                        yOffsetMultiplier: 0,
                        isWiggling: false)
    }
}
