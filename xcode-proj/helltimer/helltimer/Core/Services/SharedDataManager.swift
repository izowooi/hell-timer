//
//  SharedDataManager.swift
//  helltimer
//
//  앱에서 위젯 갱신을 요청하는 창구 - 메인 앱 전용
//

import Foundation
import WidgetKit

@MainActor
final class SharedDataManager {
    static let shared = SharedDataManager()

    private init() {}

    /// 위젯은 `EventSchedule` 로 직접 계산하므로 전달할 데이터는 없고, 타임라인만 다시 만들게 한다.
    func reloadWidgets() {
        WidgetCenter.shared.reloadAllTimelines()
    }
}
