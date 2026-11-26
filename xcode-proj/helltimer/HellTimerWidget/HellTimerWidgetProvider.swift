//
//  HellTimerWidgetProvider.swift
//  HellTimerWidget
//
//  위젯 타임라인 프로바이더
//

import WidgetKit
import AppIntents
import Foundation

/// 위젯 타임라인 프로바이더
struct HellTimerWidgetProvider: AppIntentTimelineProvider {

    /// 한 번에 만들어 두는 타임라인 길이
    static let timelineHorizon: TimeInterval = 12 * 60 * 60

    func placeholder(in context: Context) -> HellTimerWidgetEntry {
        .placeholder
    }

    func snapshot(for configuration: ConfigurationAppIntent, in context: Context) async -> HellTimerWidgetEntry {
        HellTimerWidgetEntry(date: Date(), configuration: configuration)
    }

    func timeline(for configuration: ConfigurationAppIntent, in context: Context) async -> Timeline<HellTimerWidgetEntry> {
        let now = Date()
        let entries = Self.entryDates(from: now).map {
            HellTimerWidgetEntry(date: $0, configuration: configuration)
        }

        return Timeline(entries: entries, policy: .after(now.addingTimeInterval(Self.timelineHorizon)))
    }

    /// 지금과, 이후 `timelineHorizon` 동안 표시 상태가 바뀌는 모든 시점
    /// (지옥물결 시작·종료, 군단 시작, 월드보스 시작)
    static func entryDates(from start: Date) -> [Date] {
        let end = start.addingTimeInterval(timelineHorizon)
        var dates: Set<Date> = [start]

        var cursor = start
        while cursor < end {
            let status = EventSchedule.helltideStatus(at: cursor)
            if let activeEnd = status.activeEndTime {
                dates.insert(activeEnd)
            }
            dates.insert(status.nextStartTime)
            cursor = status.nextStartTime
        }

        cursor = EventSchedule.nextLegion(after: start)
        while cursor < end {
            dates.insert(cursor)
            cursor = cursor.addingTimeInterval(EventSchedule.legionIntervalSeconds)
        }

        cursor = EventSchedule.nextWorldBoss(after: start)
        while cursor < end {
            dates.insert(cursor)
            cursor = cursor.addingTimeInterval(EventSchedule.worldBossIntervalSeconds)
        }

        return dates.filter { $0 <= end }.sorted()
    }
}
