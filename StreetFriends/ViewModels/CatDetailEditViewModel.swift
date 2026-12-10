//
//  CatDetailEditViewModel.swift
//  StreetFriends
//
//  Created by Hyojeong on 9/8/25.
//

import Foundation
import Observation

@Observable
final class CatDetailEditViewModel {
    // MARK: - PROPERTIES
    private let cat: Cat
    
    // 수정할 데이터
    var name: String
    var firstMetDate: Date
    var profilePhotoData: Data
    var pickedPhotoData: Data?
    
    // 첫 만남으로 고를 수 있는 마지막 날짜(가장 오래된 추억 날짜, 없으면 오늘)
    let latestFirstMetDate: Date
    
    // UI 상태
    var isSaving: Bool = false
    var error: String?
    var existingNames: Set<String> = []
    
    // NAVIGATION, ALERT
    var showDiscardAlert: Bool = false
    var shouldDismiss: Bool = false
    
    // 초기 스냅샷
    private let initialName: String
    private let initialFirstMetDate: Date
    private let initialProfilePhotoData: Data
    
    init(cat: Cat) {
        self.cat = cat
        
        let earliestEncounter = cat.encounterList.min(by: { $0.date < $1.date })
        let latestFirstMetDate = min(earliestEncounter?.date ?? .now, .now)
        
        // 초기 편집값 세팅
        let firstMetDate = min(cat.firstMetDate ?? latestFirstMetDate, latestFirstMetDate)
        let photo = cat.profilePhoto ?? cat.encounterList.min(by: { $0.date < $1.date })?.photo ?? Data()
        
        self.name = cat.name
        self.firstMetDate = firstMetDate
        self.profilePhotoData = photo
        self.latestFirstMetDate = latestFirstMetDate
        
        // 스냅샷 저장
        self.initialName = cat.name
        self.initialFirstMetDate = firstMetDate
        self.initialProfilePhotoData = photo
    }
    
    // 현재 사진(선택한 게 있으면 그거, 아니면 기존)
    var currentPhotoData: Data { pickedPhotoData ?? profilePhotoData }
    
    // 이름 중복 여부(빈 이름은 중복 X)
    var isDuplicate: Bool {
        let normalized = Cat.normalizedName(name)
        guard normalized != initialName else { return false }
        return !normalized.isEmpty && existingNames.contains(normalized)
    }
    
    var canSave: Bool {
        !Cat.normalizedName(name).isEmpty && hasUnsavedChanges && !isDuplicate
    }
    
    // 변경 여부
    var hasUnsavedChanges: Bool {
        let nameChanged = name.trimmingCharacters(in: .whitespacesAndNewlines) != initialName
        let dateChanged = firstMetDate != initialFirstMetDate
        let photoChanged = currentPhotoData != initialProfilePhotoData
        
        return nameChanged || dateChanged || photoChanged
    }
    
    // MARK: - Actions
    // 화면이 나타날 때 등록된 이름 목록 불러오기(자기 자신 제외)
    @MainActor
    func loadExistingNames(using repo: CatRepository) {
        existingNames = (try? repo.catNames(excluding: cat.id)) ?? []
    }
    
    // 변경하고 뒤로가기 누르면 Alert, 변경 저장 후 뒤로가기 누르면 Dismiss
    @MainActor
    func onTapBack() {
        if hasUnsavedChanges {
            showDiscardAlert = true
        } else {
            shouldDismiss = true
        }
    }
    
    // Alert 수정하기 버튼 액션
    @MainActor
    func confirmSaveAndDismiss(using repo: CatRepository) {
        if save(using: repo) {
            showDiscardAlert = false
            shouldDismiss = true
        }
    }
    
    // Alert 뒤로가기 버튼 액션
    @MainActor
    func cancelDiscard() {
        showDiscardAlert = false
    }
    
    // 저장하기 버튼 액션
    @MainActor
    func onTapSave(using repo: CatRepository) {
        guard canSave else { return }
        if save(using: repo) {
            shouldDismiss = true
        }
    }
    
    private func save(using repo: CatRepository) -> Bool {
        guard canSave else { return false }
        isSaving = true
        defer { isSaving = false }
                
        do {
            try repo.updateCat(cat,
                               name: name.trimmingCharacters(in: .whitespacesAndNewlines),
                               firstMetDate: firstMetDate,
                               profilePhoto: currentPhotoData)
            return true
        } catch {
            self.error = error.localizedDescription
            return false
        }
    }
}
