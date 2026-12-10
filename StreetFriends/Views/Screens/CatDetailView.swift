//
//  CatDetailView.swift
//  StreetFriends
//
//  Created by Hyojeong on 9/2/25.
//

import SwiftUI

struct CatDetailView: View {
    // MARK: - PROPERTIES
    @Environment(\.catRepository) private var catRepository
    @Environment(DataRefreshCenter.self) private var refreshCenter
    @Environment(\.dismiss) private var dismiss
    @Environment(\.displayScale) private var displayScale

    @State private var viewModel: CatDetailViewModel
    @State private var showDeleteAlert = false
    @State private var headerProgress: CGFloat = 0
    @State private var shareCardWidth: CGFloat = 0
    private var isCollapsed: Bool { headerProgress >= 0.85 }
    
    init(catID: UUID) {
        _viewModel = State(initialValue: CatDetailViewModel(catID: catID))
    }
    
    // MARK: - BODY
    var body: some View {
        ZStack(alignment: .top) {
            Background()
            
            ResizableHeaderScrollView(minimumHeight: 110,
                                      maximumHeight: 284,
                                      onProgress: { headerProgress = $0 }
            ) { progress, safeArea in
                // MARK: - HEADER
                CatDetailHeader(imageData: viewModel.profilePhoto,
                                maxHeight: 284,
                                fadeProgress: progress,
                                info: .init(name: viewModel.name,
                                            firstMetDate: viewModel.firstMetDateText))
            } content: {
                // MARK: - CONTENT
                VStack(spacing: 40) {
                    ForEach(viewModel.encounters) { encounter in
                        PolaroidCardView(
                            info: .detail(encounter: encounter,
                                          catImageData: encounter.photo,
                                          encounterNote: encounter.note,
                                          encounterDate: encounter.date),
                            destination: {
                                EncounterDetailView(encounterID: encounter.id)
                            }
                        )
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 40)
            } //: RESIZABLE HEADER SCROLLVIEW
        } //: ZSTACK
        .background {
            GeometryReader { proxy in
                Color.clear
                    .onAppear {
                        shareCardWidth = max(0, proxy.size.width - 40)
                    }
                    .onChange(of: proxy.size.width) { _, newWidth in
                        shareCardWidth = max(0, newWidth - 40)
                    }
            }
        }
        .task(id: refreshCenter.version) {
            viewModel.load(using: catRepository)
            
            // 공유 카드는 무거워서 화면 전환이 끝난 뒤에 만들기
            try? await Task.sleep(for: .milliseconds(400))
            guard !Task.isCancelled, shareCardWidth > 0 else { return }
            viewModel.prepareShareCard(scale: displayScale, width: shareCardWidth)
        }
        .onChange(of: viewModel.shouldDismiss) { _, shouldDismiss in
            if shouldDismiss { dismiss() }
        }
        .safeAreaInset(edge: .top) {
            NavigationBar(
                title: isCollapsed ? viewModel.name : "",
                style: isCollapsed ? .solid : .clear,
                leading: {
                    Button { dismiss() }
                    label: { Image(.chevronLeftPaper).barIconTapArea()  }
                        .barIconAccessibility("뒤로 가기", image: .chevronLeft)
                },
                trailing: {
                    HStack(spacing: 0) {
                        Button {
                            Haptic.favoriteToggled()
                            viewModel.toggleFavorite(using: catRepository)
                        } label: {
                            Image(viewModel.isFavorite ? .selectTrue : .selectFalse)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 24, height: 24)
                                .barIconTapArea()
                        }
                        .barIconAccessibility("즐겨찾기", systemImage: viewModel.isFavorite ? "heart.fill" : "heart")
                        .accessibilityAddTraits(viewModel.isFavorite ? .isSelected : [])
                        Menu {
                            if let cat = viewModel.cat {
                                NavigationLink {
                                    EncounterInputView(existingCat: cat, dismissesOnSave: true)
                                } label: {
                                    Text("추억쌓기")
                                }
                                
                                NavigationLink {
                                    CatDetailEditView(cat: cat)
                                } label: {
                                    Text("친구 수정")
                                }
                            }
                            
                            if let item = viewModel.shareItem,
                               let data = viewModel.profilePhoto,
                               let preview = UIImage(data: data) {
                                ShareLink(item: item,
                                          message: Text("귀여운 친구 \(viewModel.name)\(viewModel.name.eulReul) 소개할게요!"),
                                          preview: SharePreview("🐾 \(viewModel.name) 🐾", image: Image(uiImage: preview))
                                ) { Text("친구 공유") }
                            }
                            
                            Button("친구 삭제", role: .destructive) {
                                showDeleteAlert = true
                            }
                        } label: {
                            Image(.morePaper)
                                .barIconTapArea()
                        }
                        .barIconAccessibility("더보기", image: .more)
                    }
                }
            )
            .animation(.easeInOut(duration: 0.4), value: isCollapsed)
        }
        .overlay {
            if showDeleteAlert {
                CustomAlert(role: .delete(name: viewModel.name),
                            isPresented: $showDeleteAlert) {
                    viewModel.delete(repo: catRepository)
                } rightAction: { }
            }
        }
    }
}

#if DEBUG
#Preview {
    let cat = Cat.previewOne
    let repo = PreviewCatRepository(cats: [cat])
    
    NavigationStack {
        CatDetailView(catID: cat.id)
            .environment(\.catRepository, repo)
            .environment(DataRefreshCenter())
    }
}
#endif
