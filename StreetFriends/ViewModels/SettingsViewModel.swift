//
//  SettingsViewModel.swift
//  StreetFriends
//
//  Created by kimhyojeong on 12/10/26.
//

import Foundation
import Observation
import MessageUI
import UIKit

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
    var isShowingMailComposer = false
    
    enum ContactResult {
        case composingMail // 메일 작성 화면 띄움
        case copiedEmail // 메일 앱 계정 없으면 주소 복사
    }
    
    init(bundle: Bundle = .main) {
        let version = bundle.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "-"
        let build = bundle.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "-"
        versionText = "\(version)(\(build))"
    }
    
    // MARK: - 문의하기
    @MainActor
    func contact() -> ContactResult {
        if MFMailComposeViewController.canSendMail() {
            isShowingMailComposer = true
            return .composingMail
        } else {
            UIPasteboard.general.string = AppLinks.supportEmail
            return .copiedEmail
        }
    }
    
    let mailSubject = "[길거리친구들 문의]"
    
    @MainActor
    var mailBody: String {
        """
        문의 내용을 적어 주세요.
        
        
        
        ──────────
        앱 버전: \(versionText)
        기기: \(Self.deviceModel)
        iOS: \(UIDevice.current.systemVersion)
        """
    }
    
    /// 기기 모델 식별자 (예: iPhone17,1)
    private static var deviceModel: String {
        var systemInfo = utsname()
        uname(&systemInfo)
        return withUnsafeBytes(of: &systemInfo.machine) { buffer in
            String(decoding: buffer.prefix { $0 != 0 }, as: UTF8.self)
        }
    }
}
