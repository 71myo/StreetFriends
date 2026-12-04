//
//  CatNameInputView.swift
//  StreetFriends
//
//  Created by Hyojeong on 8/29/25.
//

import SwiftUI

struct CatNameInputView: View {
    // MARK: - PROPERTIES
    @Environment(\.catRepository) private var catRepository
    @Environment(Router.self) private var router
    @State private var viewModel = CatNameInputViewModel()
    @FocusState private var nameFocused: Bool
    
    // MARK: - BODY
    var body: some View {
        ZStack(alignment: .top) {
            Background(.imgBackground)
                .dimmedForIncreasedContrast()
            
            ScrollView {
                VStack(spacing: 20)  {
                    Text("새로운 친구의 이름은?")
                        .foregroundStyle(.white)
                        .font(.pretendard(.semiBold, size: 24))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .fixedSize(horizontal: false, vertical: true) // 세로로 줄이지 않기
                    VStack(alignment: .leading, spacing: 8) {
                        AppInputField(
                            text: $viewModel.name,
                            placeholder: "\(Cat.nameMaxLength)글자 이하로 입력해 주세요.",
                            maxLength: Cat.nameMaxLength,
                            externalFocus: $nameFocused,
                            accessibilityHintText: viewModel.isDuplicate ? DuplicateNameNotice.message : "") { _ in }
                            .padding(10)
                            .frame(minHeight: 44)
                            .background(Color.white)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                            .inputFieldBorder(isError: viewModel.isDuplicate)
                        
                        if viewModel.isDuplicate {
                            DuplicateNameNotice()
                        }
                    }
                    .animation(DuplicateNameNotice.animation, value: viewModel.isDuplicate)
                } //: 콘텐츠 VSTACK
                .padding(.horizontal, 20)
                .padding(.vertical, 40)
                .contentShape(Rectangle())
                .onTapGesture { nameFocused = false }
            } //: ScrollView
            .scrollBounceBehavior(.basedOnSize) // 내용이 화면보다 작으면 튕기지 않게 함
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
        .safeAreaInset(edge: .bottom) {
            PrimaryButton(kind: .next, isEnabled: viewModel.canGoNext) {
                router.push(.encounterInput(catName: viewModel.trimmedName))
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 12)
        }
        .onAppear {
            viewModel.name = viewModel.trimmedName
        }
        .task {
            viewModel.loadExistingNames(using: catRepository)
        }
    }
}

#if DEBUG
#Preview {
    CatNameInputView()
        .environment(Router())
        .environment(\.catRepository, PreviewCatRepository())
}
#endif
