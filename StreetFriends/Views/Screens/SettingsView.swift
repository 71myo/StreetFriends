//
//  SettingsView.swift
//  StreetFriends
//
//  Created by kimhyojeong on 12/10/26.
//

import SwiftUI

struct SettingsView: View {
    // MARK: - PROPERTIES
    @Environment(Router.self) private var router
    @Environment(ToastCenter.self) private var toastCenter
    @Environment(\.openURL) private var openURL
    @State private var viewModel = SettingsViewModel()

    // MARK: - BODY
    var body: some View {
        ZStack(alignment: .top) {
            Background()
            
            VStack(spacing: 12) {
                SettingsRow(title: "알림 설정") {
                    Task {
                        if let url = await viewModel.notificationSettingsURL() {
                            openURL(url)
                        }
                    }
                }
                SettingsRow(title: "자주 묻는 질문") { viewModel.presentedWebPage = .faq }
                SettingsRow(title: "문의하기") {
                    if viewModel.contact() == .copiedEmail {
                        toastCenter.show(.emailCopied)
                    }
                }
                SettingsRow(title: "개인정보 처리방침") { viewModel.presentedWebPage = .privacyPolicy }
                SettingsRow(title: "오픈소스 라이선스") { viewModel.presentedWebPage = .openSourceLicense }
                SettingsInfoRow(title: "버전", value: viewModel.versionText)
            }
            .padding(.horizontal, 20)
            .padding(.top, 40)
        } //: ZSTACK
        .safeAreaInset(edge: .top) {
            NavigationBar(title: "설정",
                          leading: {
                Button { router.pop() }
                label: { Image(.chevronLeftPaper).barIconTapArea()}.barIconAccessibility("뒤로 가기", image: .chevronLeft) },
                          trailing: {})
        }
        .sheet(item: $viewModel.presentedWebPage) { page in
            SafariView(url: page.url)
        }
        .sheet(isPresented: $viewModel.isShowingMailComposer) {
            MailComposeView(recipient: AppLinks.supportEmail,
                            subject: viewModel.mailSubject,
                            body: viewModel.mailBody)
        }
    }
}

// MARK: - 누를 수 있는 줄 (오른쪽 화살표)
private struct SettingsRow: View {
    let title: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Text(title)
                Spacer()
                Image(.chevronRight)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 20, height: 20)
                    .foregroundStyle(.netural40)
                    .accessibilityHidden(true)
            }
            .font(.pretendard(.regular, size: 16))
            .foregroundStyle(.netural80)
            .frame(minHeight: 35)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - 정보만 보여 주는 줄 (버전)
private struct SettingsInfoRow: View {
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Text(title)
            Spacer()
            Text(value)
                .foregroundStyle(.netural50)
        }
        .font(.pretendard(.regular, size: 16))
        .foregroundStyle(.netural80)
        .frame(minHeight: 46)
        .accessibilityElement(children: .combine) // VoiceOver: "버전, 1.0(3)" 한 번에
    }
}

#Preview {
    NavigationStack {
        SettingsView()
            .environment(Router())
            .environment(ToastCenter())
    }
}
