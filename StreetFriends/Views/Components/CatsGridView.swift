//
//  CatsGridView.swift
//  StreetFriends
//
//  Created by Hyojeong on 9/1/25.
//

import SwiftUI

struct CatsGridView<Destination: View>: View {
    // MARK: - PROPERTIES
    let cats: [Cat]
    let favoriteIDs: Set<UUID>
    var columns: Int = 3
    var spacing: CGFloat = 4
    let destination: (Cat) -> Destination
    let onToggleFavorite: (Cat) -> Void
    
    private var gridItems: [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: spacing), count: columns)
    }
    
    var body: some View {
        LazyVGrid(columns: gridItems, spacing: spacing) {
            ForEach(cats) { cat in
                NavigationLink {
                    destination(cat)
                } label: {
                    CatSquareView(
                        catImageData: cat.profilePhoto,
                        type: .favorite(
                            isOn: favoriteIDs.contains(cat.id),
                            name: cat.name,
                            action: { onToggleFavorite(cat) }
                        )
                    )
                }
            }
        }
    }
}

#if DEBUG
#Preview {
    CatsGridView(cats: [.previewOne, .previewTwo, .previewThree],
                     favoriteIDs: [Cat.previewOne.id],
                     destination: { _ in EmptyView() },
                     onToggleFavorite: { _ in })
}
#endif
