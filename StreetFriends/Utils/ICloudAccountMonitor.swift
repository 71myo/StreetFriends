//
//  ICloudAccountMonitor.swift
//  StreetFriends
//
//  Created by kimhyojeong on 12/4/26.
//

import CloudKit
import Observation

/// iCloud 로그인 상태를 확인해서 화면에 알려 주는 객체
@MainActor
@Observable
final class ICloudAccountMonitor {
    enum Status {
        case checking     // 확인 전
        case available    // 로그인됨
        case noAccount    // 로그아웃
        case unavailable  // 확인 불가 (제한, 일시적 오류, 네트워크 등)
    }

    private(set) var status: Status = .checking

    private let container = CKContainer(identifier: SharedModelContainer.cloudKitContainerID)

    /// iCloud 로그인 상태를 다시 확인
    func refresh() async {
        do {
            let accountStatus = try await container.accountStatus()
            switch accountStatus {
                case .available: status = .available
                case .noAccount: status = .noAccount
                default:         status = .unavailable
            }
        } catch {
            status = .unavailable
        }
    }
}
