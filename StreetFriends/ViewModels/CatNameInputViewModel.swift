//
//  CatNameInputViewModel.swift
//  StreetFriends
//
//  Created by kimhyojeong on 12/4/26.
//

import Foundation
import Observation

@Observable
final class CatNameInputViewModel {
    var name: String = ""
    private var existingNames: Set<String> = []
    
    var trimmedName: String { Cat.normalizedName(name) }
    var isDuplicate: Bool { existingNames.contains(trimmedName) }
    var canGoNext: Bool { !trimmedName.isEmpty && !isDuplicate }
    
    // 화면이 나타날 때 등록된 이름 목록 불러오기
    @MainActor
    func loadExistingNames(using repo: CatRepository) {
        existingNames = (try? repo.catNames(excluding: nil)) ?? []
    }
}
