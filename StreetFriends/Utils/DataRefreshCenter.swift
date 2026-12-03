//
//  DataRefreshCenter.swift
//  StreetFriends
//
//  Created by kimhyojeong on 12/3/26.
//

import Observation

/// 데이터가 바뀌었을 때 목록 화면들이 다시 불러오도록 알려 주는 번호표
@Observable
final class DataRefreshCenter {
    private(set) var version = 0

    func refresh() {
        version += 1
    }
}
