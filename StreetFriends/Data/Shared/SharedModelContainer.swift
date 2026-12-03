//
//  SharedModelContainer.swift
//  StreetFriends
//
//  Created by Hyojeong on 12/23/25.
//

import Foundation
import SwiftData

enum SharedModelContainer {
    static let appGroupID = "group.hyojeong.StreetFriends"
    static let cloudKitContainerID = "iCloud.com.hyojeong.StreetFriends"
    static let schema = Schema([Cat.self, Encounter.self])
    
    /// 앱용: 저장소를 iCloud와 동기화
    static let appContainer: ModelContainer = makeContainer(cloudKitDatabase: .private(cloudKitContainerID))
    
    /// 위젯용: 동기화 없이 저장소 파일을 읽기만 함
    static let widgetContainer: ModelContainer = makeContainer(cloudKitDatabase: .none)
    
    static var container: ModelContainer = {
        do {
            guard let groupURL = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroupID)
            else {
                fatalError("App Group containerURL 생성 실패: \(appGroupID)")
            }
            // SwiftData 저장 파일 위치를 App Group 내부로 고정
            let storeURL = groupURL.appendingPathComponent("StreetFriends.store")
            let config = ModelConfiguration(schema: schema, url: storeURL)
            return try ModelContainer(for: schema, configurations: config)
        } catch {
            fatalError("ModelContainer 생성 실패: \(error)")
        }
    }()
    
    private static func makeContainer(
        cloudKitDatabase: ModelConfiguration.CloudKitDatabase
    ) -> ModelContainer {
        do {
            // SwiftData 저장 파일 위치를 App Group 내부로 고정
            let config = ModelConfiguration(
                schema: schema,
                url: storeURL,
                cloudKitDatabase: cloudKitDatabase
            )
            return try ModelContainer(for: schema, configurations: config)
        } catch {
            fatalError("ModelContainer 생성 실패: \(error)")
        }
    }

    static var storeURL: URL {
        guard let groupURL = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroupID)
        else { fatalError("App Group containerURL 생성 실패: \(appGroupID)") }
        return groupURL.appendingPathComponent("StreetFriends.store")
    }
    
    static func storeURLDebug() -> String {
        guard let groupURL = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroupID) else {
            return "NO GROUP URL"
        }
        return groupURL.appendingPathComponent("StreetFriends.store").path
    }
}
