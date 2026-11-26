//
//  HellTimerWidgetEntry.swift
//  HellTimerWidget
//
//  위젯 타임라인 엔트리
//

import WidgetKit
import Foundation

/// 위젯 타임라인 엔트리
///
/// 남은 시간은 엔트리에 숫자로 담지 않는다. 뷰가 목표 시각까지 `Text(timerInterval:)` 로
/// 직접 카운트다운하므로, 엔트리는 상태가 바뀌는 시점(이벤트 시작·종료)에만 있으면 된다.
struct HellTimerWidgetEntry: TimelineEntry {
    let date: Date
    let helltide: EventSchedule.HelltideStatus
    let nextLegionTime: Date
    let nextWorldBossTime: Date
    let configuration: ConfigurationAppIntent

    init(date: Date, configuration: ConfigurationAppIntent) {
        self.date = date
        self.helltide = EventSchedule.helltideStatus(at: date)
        self.nextLegionTime = EventSchedule.nextLegion(after: date)
        self.nextWorldBossTime = EventSchedule.nextWorldBoss(after: date)
        self.configuration = configuration
    }

    /// 지옥물결 카운트다운 목표 (진행 중이면 종료 시각, 아니면 다음 시작 시각)
    var helltideCountdownTarget: Date {
        helltide.activeEndTime ?? helltide.nextStartTime
    }

    /// `date` 부터 `target` 까지의 카운트다운 구간
    func countdown(to target: Date) -> ClosedRange<Date> {
        date...max(date, target)
    }

    static var placeholder: HellTimerWidgetEntry {
        HellTimerWidgetEntry(date: Date(), configuration: ConfigurationAppIntent())
    }
}
