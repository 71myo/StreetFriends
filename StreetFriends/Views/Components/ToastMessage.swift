//
//  ToastMessage.swift
//  StreetFriends
//
//  Created by kimhyojeong on 11/6/26.
//

import SwiftUI

struct ToastMessage: View {
    enum Kind: Equatable {
        case registerCat(name: String)
        case addEncounter(name: String)
        case firstMetDateMoved(date: Date)
        case emailCopied
        
        var message: String {
            switch self {
            case .registerCat(let name):
                return "\(name)\(name.eulReul) 친구로 등록했어요"
            case .addEncounter(let name):
                return "\(name)\(name.waGwa)의 추억을 쌓았어요"
            case .firstMetDateMoved(let date):
                return "첫만남을 \(date.fullDateKR)로 바꿨어요"
            case .emailCopied:
                return "메일 주소를 복사했어요"
            }
        }
    }
    
    let kind: Kind
    
    var body: some View {
        Text(kind.message)
            .font(.pretendard(.medium, size: 16))
            .foregroundStyle(.netural20)
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .padding(.horizontal, 16)
            .frame(maxWidth: .infinity, minHeight: 48)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(.blue60)
                    .shadow(color: .black.opacity(0.2), radius: 4, x: 0, y: 2)
            )
            .padding(.horizontal, 50)
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    }
}

#Preview {
    ToastMessage(kind: .registerCat(name: "찐빵이"))
    ToastMessage(kind: .addEncounter(name: "콩나물"))
    ToastMessage(kind: .registerCat(name: "여덟글자의고양이"))
}
