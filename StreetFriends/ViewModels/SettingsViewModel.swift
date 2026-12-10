//
//  SettingsViewModel.swift
//  StreetFriends
//
//  Created by kimhyojeong on 12/10/26.
//

import Foundation
import Observation

/// 설정에서 앱 안 브라우저로 여는 페이지
enum SettingsWebPage: String, Identifiable {
    case faq
    case privacyPolicy
    case openSourceLicense
    
    var id: String { rawValue }
    
    var url: URL {
        switch self {
        case .faq: AppLinks.faq
        case .privacyPolicy: AppLinks.privacyPolicy
        case .openSourceLicense: AppLinks.openSourceLicense
        }
    }
}

@Observable
final class SettingsViewModel {
    let versionText: String
    var presentedWebPage: SettingsWebPage?
    
    init(bundle: Bundle = .main) {
        let version = bundle.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "-"
        let build = bundle.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "-"
        versionText = "\(version)(\(build))"
    }
}
