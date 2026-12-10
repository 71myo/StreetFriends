//
//  EncounterInputView.swift
//  StreetFriends
//
//  Created by Hyojeong on 8/29/25.
//

import SwiftUI

struct EncounterInputView: View {
    // MARK: - PROPERTIES
    @Environment(\.catRepository) private var catRepository
    @Environment(Router.self) private var router
    @Environment(\.dismiss) private var dismiss
    @Environment(ToastCenter.self) private var toastCenter
    @State private var viewModel: EncounterInputViewModel
    @State private var pickedImage: UIImage? // UI 표시용
    
    @FocusState private var isNoteFocused: Bool
    private let noteSectionID = "noteSection"
    private let dismissesOnSave: Bool // true면 저장 후 이전 화면으로, false면 홈으로
    
    init(newCatName: String) {
        _viewModel = State(initialValue: EncounterInputViewModel(target: .newCat(name: newCatName)))
        dismissesOnSave = false
    }

    init(existingCat: Cat, dismissesOnSave: Bool = false) {
        _viewModel = State(initialValue: EncounterInputViewModel(target: .existingCat(existingCat)))
        self.dismissesOnSave = dismissesOnSave
    }
    
    // MARK: - BODY
    var body: some View {
        ZStack(alignment: .top) {
            Background()
            
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(spacing: 40) {
                        // MARK: - 사진 선택
                        PhotoPickerCard(image: $pickedImage, imageData: $viewModel.photoData)
                            .frame(height: 210)
                        
                        // MARK: - 친구 일지 섹션
                        VStack(spacing: 12) {
                            SectionHeaderView(type: .plain, title: "친구 일지") { }
                            NoteEditorCard(text: $viewModel.note, isFocused: $isNoteFocused)
                                .frame(height: 183)
                        }
                        .id(noteSectionID)
                        
                        // MARK: - 마주친 날 섹션
                        VStack(alignment: .leading, spacing: 12) {
                            SectionHeaderView(type: .plain, title: "마주친 날") { }
                            DatePickerRow(title: "마주친 날", date: $viewModel.date)
                        }
                    } //: 콘텐츠 VSTACK
                    .padding(.horizontal, 20)
                    .padding(.vertical, 24)
                    .contentShape(Rectangle())
                    .onTapGesture { isNoteFocused = false }
                } //: SCROLL
                .scrollDismissesKeyboard(.immediately)
                .contentMargins(.bottom, isNoteFocused ? 200 : 0, for: .scrollContent)
                .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardDidShowNotification)) { _ in
                    guard isNoteFocused else { return }
                    withAnimation { proxy.scrollTo(noteSectionID, anchor: .top) }
                }
            } //: SCROLLREADER
        } //: ZSTACK
        .safeAreaInset(edge: .top) {
            NavigationBar(title: viewModel.title,
                          leading: {
                Button { dismiss() }
                label: { Image(.chevronLeft).barIconTapArea() }
                    .barIconAccessibility("뒤로 가기", image: .chevronLeft)
            },
                          trailing: {})
        }
        .safeAreaInset(edge: .bottom) {
            PrimaryButton(kind: .save, isEnabled: viewModel.canSave && !viewModel.isSaving) {
                let ok = viewModel.saveNewCatEncounter(using: catRepository)
                guard ok else { return }
                
                switch viewModel.target {
                case .newCat(let name):
                    toastCenter.show(.registerCat(name: name))
                case .existingCat(let cat):
                    if let moved = viewModel.movedFirstMetDate {
                        toastCenter.show(.firstMetDateMoved(date: moved))
                    } else {
                        toastCenter.show(.addEncounter(name: cat.name))
                    }
                }
                
                if dismissesOnSave {
                    dismiss() // 상세에서 왔으면 상세로
                } else {
                    router.popToRoot() // 홈의 추억쌓기에서 왔으면 홈으로
                }
            }
            .padding(.horizontal, 20).padding(.vertical, 12)
            .background(Color.white)
        }
    }
}

#if DEBUG
#Preview("New Cat Flow") {
    EncounterInputView(newCatName: "찐빵이")
        .environment(Router())
        .environment(ToastCenter())
        .environment(\.catRepository, PreviewCatRepository())
}

#Preview("Existing Cat Flow") {
    EncounterInputView(existingCat: .previewOne)
        .environment(Router())
        .environment(ToastCenter())
        .environment(\.catRepository, PreviewCatRepository())
}
#endif
