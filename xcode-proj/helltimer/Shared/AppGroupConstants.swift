//
//  AppGroupConstants.swift
//  helltimer
//
//  App Group 상수 및 공유 데이터 - 앱과 위젯 모두에서 사용
//

import Foundation

/// App Group 상수
enum AppGroupConstants {
    /// App Group Identifier
    /// Xcode에서 앱과 위젯 모두에 이 App Group을 추가해야 합니다
    static let suiteName = "group.com.izowooi.helltimer"

    /// UserDefaults Keys
    enum Keys {
        static let userSettings = "userSettings"
    }
}

/// App Group UserDefaults 접근자
final class SharedUserDefaults {
    static let shared = SharedUserDefaults()

    let userDefaults: UserDefaults

    private init() {
        // App Group UserDefaults 사용, 없으면 standard 사용
        self.userDefaults = UserDefaults(suiteName: AppGroupConstants.suiteName) ?? .standard
    }
}
