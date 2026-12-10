//
//  ContentView.swift
//  StreetFriends
//
//  Created by Hyojeong on 8/13/25.
//

import SwiftUI
import SwiftData
import CoreData
import Combine
import WidgetKit
import CloudKit

struct ContentView: View {
    // MARK: - PROPERTY
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var router = Router()
    @State private var isLaunch: Bool = true
    @State private var deepLink = DeepLinkStore.shared
    @State private var toastCenter = ToastCenter()
    @State private var refreshCenter = DataRefreshCenter()
    @State private var iCloudMonitor = ICloudAccountMonitor()
    private var catRepository: CatRepository { SwiftDataCatRepository(context: modelContext) }
    
    // MARK: - BODY
    var body: some View {
        if isLaunch {
            LaunchView()
                .transition(.opacity)
                .onAppear {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            self.isLaunch = false
                        }
                    }
                }
        } else {
            NavigationStack(path: $router.path) {
                HomeView()
                    .transition(.opacity)
                    .navigationDestination(for: Route.self) { route in
                        switch route {
                        case .addCatChoice: AddCatChoiceView()
                        case .catNameInput: CatNameInputView()
                        case .encounterInput(let name): EncounterInputView(newCatName: name)
                        case .catDetail(let catID):
                            CatDetailView(catID: catID)
                        case .settings: SettingsView()
                        }
                    }
            }
            .environment(\.catRepository, catRepository)
            .environment(router)
            .environment(toastCenter)
            .environment(refreshCenter)
            .environment(iCloudMonitor)
            .overlay(alignment: .top) {
                if let toast = toastCenter.current {
                    ToastMessage(kind: toast.kind)
                        .padding(.top, 20)
                        .id(toast.id)
                        .transition(reduceMotion ? .opacity : .move(edge: .top).combined(with: .opacity))
                        .allowsHitTesting(false) // 토스트 중에도 버튼 눌리도록
                        .accessibilityHidden(true)
                }
            }
            .animation(.easeInOut(duration: 0.25), value: toastCenter.current)
            .onChange(of: scenePhase, initial: true) { _, phase in
                guard phase == .active else { return }
                refreshCenter.refresh()
                Task { await iCloudMonitor.refresh() }
                rescheduleAnniversaries()
            }
            .onReceive(NotificationCenter.default.publisher(for: .NSPersistentStoreRemoteChange).debounce(for: .seconds(1), scheduler: RunLoop.main)) { _ in
                refreshCenter.refresh()
                WidgetCenter.shared.reloadAllTimelines()
                rescheduleAnniversaries()
            }
            .onReceive(NotificationCenter.default.publisher(for: .CKAccountChanged).receive(on: RunLoop.main)) { _ in
                Task { await iCloudMonitor.refresh() }
            }
            .onChange(of: deepLink.pendingCatID, initial: true) { _, catID in
                guard let catID else { return }
                router.popToRoot()
                router.push(.catDetail(catID: catID))
                deepLink.pendingCatID = nil      // 한 번 처리했으면 비우기
            }
        }
    }
    
    // MARK: - FUNCTIONS
    private func rescheduleAnniversaries() {
        AnniversaryNotificationScheduler.reschedule(cats: (try? catRepository.fetchAllCats()) ?? [])
    }
}

#Preview {
    ContentView()
}
