//
//  HomeView.swift
//  StreetFriends
//
//  Created by Hyojeong on 8/25/25.
//

import SwiftUI

struct HomeView: View {
    // MARK: - PROPERTIES
    @Environment(\.catRepository) private var catRepository
    @Environment(Router.self) private var router
    @Environment(DataRefreshCenter.self) private var refreshCenter
    @Environment(ICloudAccountMonitor.self) private var iCloudMonitor
    @State private var viewModel = HomeViewModel()
    @State private var screenWidth: CGFloat = 0
    @AppStorage("isICloudBannerDismissed") private var isBannerDismissed = false
    
    private var shouldShowICloudBanner: Bool {
        iCloudMonitor.status == .noAccount
        && !viewModel.isEmptyState
        && !isBannerDismissed
    }
    
    // MARK: - BODY
    var body: some View {
        ZStack {
            Background()
            
            if viewModel.isEmptyState {
                EmptyCatView(iCloudStatus: iCloudMonitor.status)
                    .accessibilityHidden(viewModel.isSearching)
                    .ignoresSafeArea(.keyboard)
            } else {
                ScrollView {
                    VStack(spacing: 40) {
                        // MARK: - 단골 친구 섹션
                        VStack(spacing: 12) {
                            SectionHeaderView(type: .plain,
                                              title: viewModel.monthlyTopCatTitle, destination: {})
                            
                            if let top = viewModel.monthlyTopCat {
                                PolaroidCardView(info: .home(cat: top.cat, catImageData: top.cat.profilePhoto,
                                                             catName: top.cat.name,
                                                             monthlyEncountersCount: top.count),
                                                 destination: { CatDetailView(catID: top.cat.id) })
                            } else {
                                PolaroidCardView(info: .homeEmpty, destination: { EmptyView() })
                            }
                        }
                        
                        // MARK: - 즐겨찾는 친구 섹션
                        VStack(spacing: 12) {
                            SectionHeaderView(type: .navigation,
                                              title: "즐겨찾는 친구",
                                              destination: { FavoriteCatsGridView() })
                            
                            FavoriteCatsHScroll(cats: viewModel.favorites,
                                                destination: { cat in CatDetailView(catID: cat.id) },
                                                onToggleFavorite: { cat in viewModel.toggleFavorite(cat: cat, repo: catRepository) })
                        }
                        
                        // MARK: - 모든 친구 섹션
                        VStack(spacing: 12) {
                            SectionHeaderView(type: .navigation,
                                              title: "모든 친구",
                                              destination: { AllCatsGridView() })
                            
                            CatsGridView(cats: viewModel.allCats,
                                         favoriteIDs: viewModel.favoriteIDs,
                                         destination: { cat in CatDetailView(catID: cat.id) },
                                         onToggleFavorite: { cat in viewModel.toggleFavorite(cat: cat, repo: catRepository) })
                        }
                    } //: 전체 VSTACK
                    .padding(.horizontal, 20)
                    .padding(.vertical, 40)
                } //: SCROLL
                .accessibilityHidden(viewModel.isSearching)
            }
        } //: ZSTACK
        .background(EdgeSwipePopEnabler())
        .onGeometryChange(for: CGFloat.self) { proxy in
            proxy.size.width
        } action: { width in
            screenWidth = width
        }
        .simultaneousGesture(
            DragGesture(minimumDistance: 20)
                .onEnded { value in
                    let horizontalAmount = value.translation.width
                    let verticalAmount = value.translation.height
                    // 고양이가 있을 때는 오른쪽 끝에서 시작한 스와이프만 (즐겨찾는 친구 가로 스크롤과 겹치지 않게)
                    let isValidStart = viewModel.isEmptyState || value.startLocation.x > screenWidth - 30
                    
                    if isValidStart && horizontalAmount < -20 && abs(horizontalAmount) > abs(verticalAmount) {
                        router.push(.addCatChoice)
                    }
                }
        )
        .task(id: refreshCenter.version) {
            await MainActor.run { viewModel.load(repo: catRepository) }
        }
        .onChange(of: iCloudMonitor.status) { _, status in
            if status == .available {
                isBannerDismissed = false
            }
        }
        .safeAreaInset(edge: .top) {
            VStack {
                NavigationBar(title: "친구들",
                              leading: {
                    Button { router.push(.settings) }
                    label: { Image(.setting).barIconTapArea() }
                        .barIconAccessibility("설정", image: .setting)
                },
                              trailing: {
                    HStack(spacing: 0) {
                        Button { viewModel.isSearching = true }
                        label: { Image(.search).barIconTapArea() }
                            .barIconAccessibility("검색", image: .search)
                        
                        Button { router.push(.addCatChoice) }
                        label: { Image(.addCatData).barIconTapArea() }
                            .barIconAccessibility("추억쌓기", image: .addCatData)
                    }
                })
                
                if shouldShowICloudBanner {
                    ICloudSignInBanner {
                        isBannerDismissed = true
                    }
                    .padding(.top, 20)
                }
            }
            .accessibilityHidden(viewModel.isSearching)
        }
        .overlay(alignment: .top) {
            CatSearchOverlay(isPresented: $viewModel.isSearching,
                             searchText: $viewModel.searchText,
                             results: viewModel.filteredCats)
            .animation(.easeInOut(duration: 0.3), value: viewModel.isSearching)
        }
    }
}

#if DEBUG
#Preview("iCloud login") {
    NavigationStack {
        HomeView()
            .environment(Router())
    }
    .environment(\.catRepository, PreviewCatRepository())
    .environment(DataRefreshCenter())
    .environment(ICloudAccountMonitor(status: .available))
}

#Preview("iCloud logout") {
    let _ = UserDefaults.standard.removeObject(forKey: "isICloudBannerDismissed")

    NavigationStack {
        HomeView()
            .environment(Router())
    }
    .environment(\.catRepository, PreviewCatRepository())
    .environment(DataRefreshCenter())
    .environment(ICloudAccountMonitor(status: .noAccount))
}
#endif
