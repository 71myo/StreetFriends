<!-- TODO: App Store 헤더 이미지(배너)로 교체 -->
<p align="center">
  <img src="https://github.com/user-attachments/assets/741630f3-7b72-4191-b3be-966762b9167e" width="100%" alt="길거리친구들 배너" />
</p>

<br>

# <img src="https://github.com/user-attachments/assets/6354b922-fd5e-40c0-89d3-0ffcb45f4b5c" width="40" alt="길거리친구들 앱 아이콘" align="center" /> 길거리친구들 Street Friends
> 길고양이를 만날 때마다 쓰는 일기 🐾

**길에서 만난 고양이를 '친구'로 등록하고, 만날 때마다 사진과 일지로 '추억'을 쌓는 iOS 앱이에요.**

<!-- TODO: 출시 후 App Store 링크로 교체 -->
[![Download on the App Store](https://img.shields.io/badge/App_Store-다운로드-0D96F6?logo=app-store&logoColor=white)](APP_STORE_URL)

| 개발 기간 | 개발 인원 | 플랫폼 | 상태 |
| :---: | :---: | :---: | :---: |
| 2025.08 ~ 2026.12 | iOS 1명 · 디자인 1명 | iOS 18.5+ | App Store 심사 중 |

<br>

## 📖 소개

<img src="https://github.com/user-attachments/assets/012ed10b-1fa9-49ab-baca-8bf71178db51" width="360" alt="의자에 누워 있는 찐빵이" />

이 앱은 길에서 친해진 치즈 고양이 **찐빵이** 덕분에 시작되었어요.
<br>
만날 때마다 찍은 사진이 사진첩에 쌓여 가면서, 그날의 기억과 이야기도 함께 남겨 두고 싶어 길거리친구들을 만들었어요.

만들면서 특히 이 세 가지에 집중했어요.
- **누구나 쓸 수 있는 앱**: VoiceOver, Dynamic Type, 색상 대비, 동작 줄이기를 실기기에서 직접 확인하며 대응
- **앱 밖까지 이어지는 경험**: 위젯, 기념일 알림, iCloud 동기화가 모두 같은 데이터를 바라보도록 설계
- **기록으로 남기는 개발**: 모든 작업을 이슈와 PR로 나누고, 39개의 PR에 고민한 부분과 테스트 항목을 남김

<br>

## 📱 주요 기능
<img src="https://github.com/user-attachments/assets/d0f680ca-a28c-42b0-83ab-3f2aecf5e462" width="100%" alt="나만의 고양이 도감, 단골 고양이부터 한 번 스친 고양이까지, 사진과 짧은 일지로 추억 쌓기, 폴라로이드 카드로 보는 추억을 보여 주는 App Store 스크린샷" />
<img src="https://github.com/user-attachments/assets/d69017e5-0aa8-4245-acfd-1131c638badb" width="100%" alt="이번 달의 단골 친구, 친구 공유 카드, 홈 화면 위젯, 첫만남 기념일 알림을 보여 주는 App Store 스크린샷" />

### 그 외 기능
- ☁️ **iCloud 동기화**: 같은 Apple ID를 쓰는 기기끼리 기록이 자동으로 동기화
- 🔔 **첫 만남 기념일 알림**: 만난 지 n년이 되는 날 알림을 보내고, 누르면 그 친구 화면으로 바로 이동
- 📷 **사진 촬영 날짜 자동 입력**: 사진을 고르면 찍은 날짜로 '마주친 날'이 자동으로 채워짐
- 🔍 **검색 & 즐겨찾기**: 띄어쓰기, 대소문자와 상관없이 이름을 찾고, 하트로 즐겨찾는 친구 모아보기
- 🌗 **홈 화면 모드 대응**: 다크, 틴트 모드에 맞춘 앱 아이콘과 위젯

<br>

## ♿ 접근성
모든 사용자가 길거리친구들을 쓸 수 있도록, 접근성을 기능 개발과 같은 비중으로 다뤘어요.

| 항목 | 내용 |
| --- | --- |
| **VoiceOver** | 아이콘 버튼 라벨, 카드 묶어 읽기, 모달 처리, 토스트·오류 음성 안내, 로터 머리말 이동 |
| **Dynamic Type** | 텍스트 스타일 기준 크기 조절, 가장 큰 글자(AX5)에서 잘림·겹침 방지, 큰 콘텐츠 뷰어 |
| **색상 대비** | Apple HIG 대비 기준으로 점검, 일부 보조 요소는 대비 증가 설정에서 보완 |
| **동작 줄이기** | 설정을 켜면 움직이는 애니메이션 대신 서서히 나타나도록 변경 |
| **터치 영역** | 아이콘 버튼 최소 44×44pt |

👉 [접근성 작업 자세히 보기](NOTION_ACCESSIBILITY_URL)

<br>

## 🛠 기술 스택

**개발 환경**: iOS 18.5+ · Xcode 26 · Swift 5 · 외부 라이브러리 없음

| 분류 | 기술 |
| --- | --- |
| UI | SwiftUI |
| 상태 관리 | Observation (`@Observable`) |
| 데이터 · 동기화 | SwiftData, CloudKit (iCloud 개인 데이터베이스) |
| 앱 확장 | WidgetKit, App Group |
| 알림 | UserNotifications (로컬 알림) |
| 아키텍처 | MVVM + Repository |
| 그 외 | PhotosUI, ImageIO, ImageRenderer · ShareLink, SafariServices, MessageUI, Swift Concurrency |
| 협업 | Git, GitHub (Issue · PR 템플릿), Figma |

<br>

## 🏗 아키텍처

**MVVM + Repository**로 화면과 로직, 데이터 저장을 나눴어요.
SwiftData의 `@Query`는 View 안에서만 쓸 수 있어, 데이터 저장과 조회를 `CatRepository`로 감싸 ViewModel이 저장 방식을 몰라도 되도록 했어요.
앱과 위젯은 App Group의 같은 저장소를 쓰고, iCloud 동기화는 앱만 맡고 위젯은 읽기만 해요.

<!-- TODO: 구조도에 CloudKit(앱만 동기화, 위젯은 읽기 전용) 추가해서 교체 -->
<img src="https://github.com/user-attachments/assets/ad76a28d-52c5-423a-a16b-d75fac1d4149" width="700" alt="View, ViewModel, CatRepository, SwiftDataCatRepository를 거쳐 App Group 공유 저장소로 이어지고, 위젯이 같은 저장소를 읽는 계층 구조" />

👉 [설계 문서 자세히 보기](NOTION_DESIGN_URL) (계층별 역할, 주요 설계, 데이터 흐름, 폴더 구조)

<br>

## 💡 핵심 고민

| 고민 | 해결 | 링크 |
| --- | --- | --- |
| **써 본 적 없는 VoiceOver** | 실기기에서 직접 듣고 문제를 정리한 뒤 시작. 중복 읽기, 묻히는 안내, 모달이 아닌 알림창을 하나씩 해결 | [PR #41](https://github.com/71myo/StreetFriends/pull/41) · [PR #59](https://github.com/71myo/StreetFriends/pull/59) |
| **큰 글자와 색상 대비** | "어떤 크기에서도 모든 내용을 읽을 수 있는가"를 기준으로, 디자인을 지켜야 하는 곳은 대비 증가 설정에서 보완 | [PR #43](https://github.com/71myo/StreetFriends/pull/43) · [PR #46](https://github.com/71myo/StreetFriends/pull/46) |
| **iCloud 동기화 붙이기** | CloudKit 규칙에 맞춰 모델 정리(unique 제거, 기본값, 관계 옵셔널), 동기화는 앱만 하고 위젯은 읽기 전용으로 분리 | [PR #62](https://github.com/71myo/StreetFriends/pull/62) · [PR #65](https://github.com/71myo/StreetFriends/pull/65) |
| **같은 친구, 다른 하트** | 즐겨찾기 섹션과 전체 목록이 서로 다른 값을 보던 문제를 같은 목록에서 걸러 내도록 바꿔 해결 | [PR #72](https://github.com/71myo/StreetFriends/pull/72) |
| **홈과 위젯이 같은 결과를** | 각자 하던 계산을 `MonthlyTopCat`으로 합치고, 동점 기준까지 정해 결과를 일치 | [PR #25](https://github.com/71myo/StreetFriends/pull/25) · [PR #50](https://github.com/71myo/StreetFriends/pull/50) |
| **데이터 규칙은 모델에** | "첫 만남은 모든 추억과 같거나 이전" 규칙을 `Cat` 모델에 두어, 어디서 저장해도 지켜지도록 함 | [PR #78](https://github.com/71myo/StreetFriends/pull/78) |

👉 [트러블 슈팅 전체 보기](NOTION_TROUBLESHOOTING_URL)
<br>
🐱 [배운 점과 첫 출시 이야기 자세히 보기](NOTION_RETROSPECTIVE_URL)
<br>

## 👥 만든 사람

| iOS | Design |
| :---: | :---: |
| <a href="https://github.com/71myo">김효정</a> | 황윤정 |
| 기획, iOS 개발 | 기획, UI/UX 디자인 |
