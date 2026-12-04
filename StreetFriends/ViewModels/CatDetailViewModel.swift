//
//  CatDetailViewModel.swift
//  StreetFriends
//
//  Created by Hyojeong on 9/6/25.
//

import SwiftUI
import Observation

@Observable
final class CatDetailViewModel {
    private let catID: UUID
    private(set) var cat: Cat?
    
    var isWorking: Bool = false
    var error: String?
    var shouldDismiss: Bool = false // 고양이가 없어지면 화면 닫기
    
    var shareItem: SharePNG?
    
    // MARK: - 화면에 보여 줄 값 (고양이가 없을 때도 안전하게)
    var name: String { cat?.name ?? "" }
    var profilePhoto: Data? { cat?.profilePhoto }
    var isFavorite: Bool { cat?.isFavorite ?? false }
    var firstMetDateText: String { cat?.firstMetDate?.yearMonthKR ?? "미정" }
    var encounters: [Encounter] {
        (cat?.encounterList ?? []).sorted { $0.date > $1.date }
    }
    
    init(catID: UUID) {
        self.catID = catID
    }
    
    @MainActor
    func load(using repo: CatRepository) {
        do {
            guard let fetched = try repo.fetchCat(id: catID) else {
                cat = nil
                shouldDismiss = true
                return
            }
            cat = fetched
        } catch {
            self.error = error.localizedDescription
        }
    }
    
    @MainActor
    func toggleFavorite(using repo: CatRepository) {
        guard let cat, !isWorking else { return }
        isWorking = true
        defer { isWorking = false }
        
        do {
            try repo.setFavorite(cat, isFavorite: !cat.isFavorite)
        } catch {
            self.error = error.localizedDescription
        }
    }
    
    @MainActor
    func delete(repo: CatRepository) {
        guard let cat else { return }
        do {
            try repo.deleteCat(cat)
            self.cat = nil
            shouldDismiss = true
        } catch {
            self.error = error.localizedDescription
        }
    }
    
    @MainActor
    func prepareShareCard(scale: CGFloat, width: CGFloat) {
        guard let cat, let firstMetDate = cat.firstMetDate else { return }

        let card = PolaroidShareCardView(
            mode: .cat(photo: cat.profilePhoto.flatMap(UIImage.init),
                       name: cat.name,
                       totalEncountersCount: cat.encounterList.count,
                       date: firstMetDate),
            cardWidth: width
        )
        
        let renderer = ImageRenderer(content: card)
        renderer.proposedSize = .init(width: width, height: card.cardHeight)
        renderer.scale = scale

        guard let uiImage = renderer.uiImage,
              let png = uiImage.pngData()
        else { return }

        self.shareItem = SharePNG(data: png)
    }
}
