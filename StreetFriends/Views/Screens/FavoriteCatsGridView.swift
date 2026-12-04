//
//  FavoriteCatsGridView.swift
//  StreetFriends
//
//  Created by Hyojeong on 9/1/25.
//

import SwiftUI

struct FavoriteCatsGridView: View {
    // MARK: - PROPERTIES
    @Environment(\.catRepository) private var catRepository
    @Environment(DataRefreshCenter.self) private var refreshCenter
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel = CatsBrowserViewModel(scope: .favorites)
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 4), count: 3)
    
    // MARK: - BODY
    var body: some View {
        ZStack {
            Background()
            
            ScrollView {
                VStack(spacing: 0) {
                    CatsGridView(cats: viewModel.displayedCats,
                                 favoriteIDs: viewModel.favoriteIDs,
                                 destination: { cat in CatDetailView(catID: cat.id) },
                                 onToggleFavorite: { cat in viewModel.toggleFavorite(cat: cat, repo: catRepository)})
                } //: VSTACK
                .padding(.horizontal, 20)
                .padding(.vertical, 40)
            } //: SCROLL
            .accessibilityHidden(viewModel.isSearching)
        } //: ZSTACK
        .safeAreaInset(edge: .top) {
            NavigationBar(title: "즐겨찾는 친구",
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
        .task(id: refreshCenter.version) {
            await MainActor.run { viewModel.load(repo: catRepository) }
        }
    }
}


#if DEBUG
#Preview {
    FavoriteCatsGridView()
        .environment(\.catRepository, PreviewCatRepository())
        .environment(DataRefreshCenter())
}
#endif
