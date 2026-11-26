import Foundation

/// 군단 이벤트 시간 계산기
/// - 25분 고정 주기, 전 세계 동시 발생 (계산식은 `EventSchedule`)
final class LegionCalculator {

    // MARK: - Constants

    static let intervalMinutes = 25
    static let intervalSeconds = EventSchedule.legionIntervalSeconds
    static let anchorTimestamp = EventSchedule.legionAnchorTimestamp

    // MARK: - Singleton

    static let shared = LegionCalculator()

    private init() {}

    // MARK: - Public Methods

    /// 다음 군단 이벤트
    func getNextEvent(at date: Date = Date()) -> LegionEvent {
        let nextEventTime = EventSchedule.nextLegion(after: date)

        return LegionEvent(
            nextEventTime: nextEventTime,
            isActive: EventSchedule.isLegionActive(at: date),
            timeRemaining: nextEventTime.timeIntervalSince(date)
        )
    }

    /// 다음 군단 이벤트까지 남은 시간 (초)
    func getTimeUntilNext(at date: Date = Date()) -> TimeInterval {
        EventSchedule.nextLegion(after: date).timeIntervalSince(date)
    }

    /// 다음 `count` 회의 군단 이벤트 시간
    func getUpcomingEvents(count: Int, from date: Date = Date()) -> [Date] {
        EventSchedule.upcoming(
            count: count,
            after: date,
            anchor: EventSchedule.legionAnchorTimestamp,
            interval: EventSchedule.legionIntervalSeconds
        )
    }
}
