//
//  EmptyCatView.swift
//  StreetFriends
//
//  Created by Hyojeong on 8/28/25.
//

import SwiftUI

struct EmptyCatView: View {
    let iCloudStatus: ICloudAccountMonitor.Status
    
    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .bottom, spacing: 8.5) {
                Text("또는 버튼 누르기")
                    .font(.pretendard(.medium, size: 18))
                    .foregroundStyle(.netural50)
                    .offset(y: 8)
                
                Image(.arrowToPlus)
                    .renderingMode(.template)
                    .foregroundStyle(.netural40)
            }
            .frame(maxWidth: .infinity, alignment: .trailing)
            .padding(.top, 11)
            
            Spacer()
            
            Image(.mysteryCat)
                .resizable()
                .scaledToFit()
                .frame(width: 142, height: 142)
            
            Text(message)
                .font(.pretendard(.medium, size: 18))
                .foregroundStyle(.netural50)
                .multilineTextAlignment(.center)
                .padding(.top, 26)
            
            // 로그인 상태에서만 보조 문구
            if iCloudStatus == .available {
                Text("다른 기기에서 쌓은 추억은 잠시 후에 나타나요.")
                    .font(.pretendard(.regular, size: 14))
                    .foregroundStyle(.netural50)
                    .multilineTextAlignment(.center)
                    .padding(.top, 12)
            }
            
            Spacer()
            Spacer()
        }
        .padding(.horizontal, 20)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityMessage)
    }
    
    // MARK: - 문구
    private var message: String {
        switch iCloudStatus {
        case .noAccount:
            return "iCloud 로그아웃 상태예요.\n로그인하면 친구들이 다시 나타나요."
        default:
            return "화면을 왼쪽으로 당겨\n친구를 추가해 보세요."
        }
    }

    private var accessibilityMessage: String {
        switch iCloudStatus {
        case .noAccount:
            return "iCloud 로그아웃 상태예요. 로그인하면 친구들이 다시 나타나요. 추억쌓기 버튼을 눌러 친구를 추가할 수도 있어요."
        case .available:
            return "아직 등록한 친구가 없어요. 추억쌓기 버튼을 눌러 친구를 추가해 보세요. 다른 기기에서 쌓은 추억은 잠시 후에 나타나요."
        default:
            return "아직 등록한 친구가 없어요. 추억쌓기 버튼을 눌러 친구를 추가해 보세요."
        }
    }
}

#Preview("로그인") {
    EmptyCatView(iCloudStatus: .available)
}

#Preview("로그아웃") {
    EmptyCatView(iCloudStatus: .noAccount)
}

#Preview("확인 전") {
    EmptyCatView(iCloudStatus: .checking)
}
