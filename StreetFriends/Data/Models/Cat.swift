//
//  Cat.swift
//  StreetFriends
//
//  Created by Hyojeong on 8/21/25.
//

import Foundation
import SwiftData

@Model
final class Cat: Identifiable {
    var id: UUID  = UUID()
    
    var name: String = ""
    var creationDate: Date = Date.now // 등록 시각(정렬용)
    var firstMetDate: Date? // 첫만남(사용자가 수정 가능, 모든 추억과 같거나 이전이어야 함)
    var profilePhoto: Data? // 첫 Encounter.photo로 초기화
    var isFavorite: Bool = false
    
    @Relationship(deleteRule: .cascade, inverse: \Encounter.cat)
    var encounters: [Encounter]? = [] // 저장용

    // 옵셔널을 풀어 둔 추억 목록(없으면 빈 배열) / 읽기용
    var encounterList: [Encounter] {
        encounters ?? []
    }

    init(name: String,
         creationDate: Date = .now,
         firstMetDate: Date? = nil,
         profilePhoto: Data? = nil,
         isFavorite: Bool = false) {
        self.name = name
        self.creationDate = creationDate
        self.firstMetDate = firstMetDate
        self.profilePhoto = profilePhoto
        self.isFavorite = isFavorite
    }
    
    // MARK: - FUNCTION
    @discardableResult
    func addEncounter(_ encounter: Encounter) -> Bool {
        if encounters == nil { encounters = [] }
        encounters?.append(encounter)
        encounter.cat = self
        
        if profilePhoto == nil { profilePhoto = encounter.photo }
        return updateFirstMetDate(with: encounter.date)
    }
    
    /// 첫 만남은 모든 추억과 같은 날이거나 그보다 이전이어야 함
    /// - 이 날짜가 첫 만남보다 이전 날이면 첫 만남을 앞당김
    /// - Returns: 기존 첫 만남이 앞당겨졌으면 true
    @discardableResult
    func updateFirstMetDate(with date: Date, calendar: Calendar = .current) -> Bool {
        guard let firstMetDate else {
            self.firstMetDate = date
            return false
        }
        guard calendar.startOfDay(for: date) < calendar.startOfDay(for: firstMetDate) else {
            return false
        }
        self.firstMetDate = date
        return true
    }
}

// MARK: - RULES
extension Cat {
    /// 고양이 이름 최대 글자 수
    static let nameMaxLength = 6
    
    /// 저장, 중복 비교에 쓰는 이름 형태(앞뒤 공백 제거)
    static func normalizedName(_ raw: String) -> String {
        raw.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
