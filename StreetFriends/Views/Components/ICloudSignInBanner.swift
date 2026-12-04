//
//  ICloudSignInBanner.swift
//  StreetFriends
//
//  Created by kimhyojeong on 12/4/26.
//

import SwiftUI

struct ICloudSignInBanner: View {
    let onClose: () -> Void

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Image(systemName: "icloud.slash")
                .font(.system(size: 18, weight: .medium))
                .foregroundStyle(.blue60)

            VStack(alignment: .leading, spacing: 4) {
                Text("iCloud에서 로그아웃되어 있어요")
                    .font(.pretendard(.semiBold, size: 15))
                    .foregroundStyle(.netural70)

                Text("로그인하면 iCloud에 저장한 친구들도 함께 보여요.")
                    .font(.pretendard(.regular, size: 14))
                    .foregroundStyle(.netural50)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .combine)
        } //: HSTACK
        .padding(16)
        .padding(.trailing, 28) // X 버튼 자리
        .background(.blue10, in: RoundedRectangle(cornerRadius: 12))
        .overlay(alignment: .topTrailing) {
            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.netural50)
                    .frame(width: 44, height: 44)   // 누르기 쉬운 최소 크기
                    .contentShape(Rectangle())
            }
            .accessibilityLabel("안내 닫기")
        }
        .padding(.horizontal, 20)
    }
}

#Preview {
    ICloudSignInBanner(onClose: {})
}
