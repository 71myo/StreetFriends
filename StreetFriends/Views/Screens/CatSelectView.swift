//
//  CatSelectView.swift
//  StreetFriends
//
//  Created by Hyojeong on 9/1/25.
//

import SwiftUI

struct CatSelectView: View {
    // MARK: - PROPERTIES
    @Environment(\.catRepository) private var catRepository
    @Environment(DataRefreshCenter.self) private var refreshCenter
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel = CatsBrowserViewModel(scope: .both)
    @State private var selectedCat: Cat?
    
    var body: some View {
        ZStack {
            Background()
            
            ScrollView {
                VStack(spacing: 40) {
                    // MARK: - 즐겨찾는 친구 섹션
                    VStack(spacing: 12) {
                        SectionHeaderView(type: .navigation,
                                          title: "즐겨찾는 친구",
                                          destination: { FavoriteCatsGridView() })
                        
                        FavoriteCatsHScroll(cats: viewModel.favorites,
                                            destination: { cat in
                            EncounterInputView(existingCat: cat)
                        },
                                            onToggleFavorite: { cat in viewModel.toggleFavorite(cat: cat, repo: catRepository) })
                    }
                    
                    // MARK: - 모든 친구 섹션
                    VStack(spacing: 12) {
                        SectionHeaderView(type: .navigation,
                                          title: "모든 친구",
                                          destination: { AllCatsGridView() })
                        
                        CatsGridView(cats: viewModel.displayedCats,
                                     favoriteIDs: viewModel.favoriteIDs,
                                     destination: { cat in
                            EncounterInputView(existingCat: cat)
                        },
                                     onToggleFavorite: { cat in viewModel.toggleFavorite(cat: cat, repo: catRepository) })
                    }
                } //: VSTACK
                .padding(.horizontal, 20)
                .padding(.vertical, 40)
            } //: SCROLL
            .accessibilityHidden(viewModel.isSearching)
        } //: ZSTACK
        .safeAreaInset(edge: .top) {
            NavigationBar(title: "추억쌓기",
                          leading: {
                Button { dismiss() }
                label: { Image(.chevronLeft).barIconTapArea() }
                    .barIconAccessibility("뒤로 가기", image: .chevronLeft)
            },
                          trailing: {
                Button { viewModel.isSearching = true }
                label: { Image(.search).barIconTapArea() }
                    .barIconAccessibility("검색", image: .search)
            })
            .accessibilityHidden(viewModel.isSearching)
        }
        .overlay(alignment: .top) {
            CatSearchOverlay(isPresented: $viewModel.isSearching,
                             searchText: $viewModel.searchText,
                             results: viewModel.searchResults)
            .animation(.easeInOut(duration: 0.3), value: viewModel.isSearching)
        }
        .navigationDestination(item: $selectedCat) { cat in
            EncounterInputView(existingCat: cat)
        }
        .task(id: refreshCenter.version) {
            await MainActor.run { viewModel.load(repo: catRepository) }
        }
    }
}

#if DEBUG
#Preview {
    CatSelectView()
        .environment(\.catRepository, PreviewCatRepository())
        .environment(DataRefreshCenter())
}
#endif
