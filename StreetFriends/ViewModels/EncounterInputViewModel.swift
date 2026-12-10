//
//  EncounterInputViewModel.swift
//  StreetFriends
//
//  Created by Hyojeong on 8/31/25.
//

import Foundation
import Observation

enum EncounterTarget {
    case newCat(name: String)
    case existingCat(Cat)
}

@Observable
final class EncounterInputViewModel {
    // 입력 상태
    var note: String = ""
    var date: Date = .now
    var photoData: Data? = nil {
        didSet { applyPhotoTakenDate() }
    }
    
    // 마지막으로 자동으로 넣은 날짜 (date가 이 값과 다르면 사용자가 직접 바꾼 것)
    private var autoFilledDate: Date

    // UI 상태
    var isSaving: Bool = false
    private(set) var movedFirstMetDate: Date? // 저장하면서 첫만남이 앞당겨졌으면 그 날짜
    
    // 사진 + 노트 필수
    var canSave: Bool {
        let hasPhoto = (photoData != nil)
        let hasNote = !note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        return hasPhoto && hasNote
    }

    // 저장 타깃
    let target: EncounterTarget
    
    init(target: EncounterTarget) {
        let now = Date.now
        self.target = target
        self.date = now
        self.autoFilledDate = now
    }
    
    // 네비게이션바 타이틀에 사용
    var title: String {
        switch target {
        case .newCat(let name):
            return name
        case .existingCat(let cat):
            return cat.name
        }
    }
    
    // 사용자가 날짜를 직접 바꾸지 않았을 때만, 사진 찍은 날짜로 맞춤 (없으면 오늘, 미래면 오늘)
    private func applyPhotoTakenDate() {
        guard date == autoFilledDate else { return }
        let newDate = min(photoData?.photoTakenDate ?? .now, .now)
        date = newDate
        autoFilledDate = newDate
    }
    
    @MainActor
    func saveNewCatEncounter(using repo: CatRepository) -> Bool {
        guard let photoData, canSave else { return false }
        isSaving = true
        defer { isSaving = false }
        
        do {
            switch target {
            case .newCat(let name):
                _ = try repo.createCatWithFirstEncounter(name: name, date: date, note: note, photoData: photoData)
                
                // 새 친구가 생기면 기념일 알림 권한 요청 + 다시 예약
                AnniversaryNotificationScheduler.requestAuthorizationAndReschedule(
                    cats: (try? repo.fetchAllCats()) ?? []
                )
                
            case .existingCat(let cat):
                let before = cat.firstMetDate
                try repo.addEncounter(to: cat, date: date, note: note, photoData: photoData)
                if let after = cat.firstMetDate, after != before {
                    movedFirstMetDate = after
                }
            }
            return true
        } catch {
            print("저장 실패: \(error)")
            return false
        }
    }
}
