//
//  SettingsViewModel.swift
//  StreetFriends
//
//  Created by kimhyojeong on 12/10/26.
//

import Foundation
import Observation

@Observable
final class SettingsViewModel {
    let versionText: String
    
    init(bundle: Bundle = .main) {
        let version = bundle.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "-"
        let build = bundle.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "-"
        versionText = "\(version)(\(build))"
    }
}
