//
//  SafariView.swift
//  StreetFriends
//
//  Created by kimhyojeong on 12/10/26.
//

import SwiftUI
import SafariServices

/// 앱을 떠나지 않고 웹 페이지를 보여 주는 앱 안 브라우저
struct SafariView: UIViewControllerRepresentable {
    let url: URL
    
    func makeUIViewController(context: Context) -> SFSafariViewController {
        let safari = SFSafariViewController(url: url)
        safari.preferredControlTintColor = UIColor(resource: .blue70)   // 완료, 공유 버튼 색
        return safari
    }
    
    func updateUIViewController(_ uiViewController: SFSafariViewController, context: Context) {}
}
