//
//  AddCatChoiceView.swift
//  StreetFriends
//
//  Created by Hyojeong on 8/29/25.
//

import SwiftUI

struct AddCatChoiceView: View {
    @Environment(Router.self) private var router
    
    var body: some View {
        ZStack {
            Background(.imgBackground)
                .dimmedForIncreasedContrast()
            
            VStack(spacing: 0) {
                Text("어떤 친구를 만났나요?")
                    .foregroundStyle(.white)
                    .font(.pretendard(.semiBold, size: 24))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 40)
                
                Spacer()
                
                NavigationLink {
                    CatSelectView()
                } label: {
                    Text("만났던 친구")
                        .font(.pretendard(.medium, size: 20))
                        .foregroundStyle(.blue90)
                        .offset(x: -3, y: 5)
                }
                .buttonStyle(FriendChoiceButtonStyle(normalImage: .addOldFriend,
                                                     pressedImage: .addOldFriendPressed))
                .padding(.horizontal, 30)
                
                Spacer()
                
                Button {
                    router.push(.catNameInput)
                } label: {
                    Text("새로운 친구")
                        .font(.pretendard(.medium, size: 20))
                        .foregroundStyle(.green100)
                        .offset(x: 15, y: 5)
                }
                .buttonStyle(FriendChoiceButtonStyle(normalImage: .addNewFriend,
                                                     pressedImage: .addNewFriendPressed))
                .padding(.horizontal, 30)
                
                Spacer()
                Spacer()
            } //: 콘텐츠 VSTACK
            .padding(.horizontal, 20)
        } //: ZSTACK
        .safeAreaInset(edge: .top) {
            NavigationBar(title: "추억쌓기",
                          style: .clear,
                          leading: {
                Button { router.pop() }
                label: { Image(.chevronLeft).barIconTapArea() }
                    .barIconAccessibility("뒤로 가기", image: .chevronLeft)
            },
                          trailing: {})
        }
    }
}

// MARK: - 버튼 스타일
/// 누르는 동안 눌림 이미지로 바뀌는 친구 선택 버튼
private struct FriendChoiceButtonStyle: ButtonStyle {
    let normalImage: ImageResource
    let pressedImage: ImageResource
    
    func makeBody(configuration: Configuration) -> some View {
        ZStack {
            Image(configuration.isPressed ? pressedImage : normalImage)
                .resizable()
                .scaledToFit()
            
            configuration.label   // 버튼 글자 ("만났던 친구")
        }
    }
}

#Preview {
    AddCatChoiceView()
        .environment(Router())
}
