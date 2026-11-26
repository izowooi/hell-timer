import Foundation

/// 지옥물결 시간 계산기
/// - 매 UTC 정시 시작, 55분 지속, 5분 휴식 (계산식은 `EventSchedule`)
final class HelltideCalculator {

    // MARK: - Constants

    /// 지옥물결 활성 시간 (55분)
    static let activeDurationMinutes = 55

    /// 지옥물결 휴식 시간 (5분)
    static let breakDurationMinutes = 5

    // MARK: - Singleton

    static let shared = HelltideCalculator()

    private init() {}

    // MARK: - Public Methods

    /// 현재 지옥물결 상태 계산
    func getCurrentStatus(at date: Date = Date()) -> HelltideEvent {
        let status = EventSchedule.helltideStatus(at: date)

        return HelltideEvent(
            nextEventTime: status.nextStartTime,
            isActive: status.isActive,
            remainingActiveTime: status.activeEndTime?.timeIntervalSince(date)
        )
    }

    /// 다음 지옥물결 시작 시간 (다음 정시)
    func getNextStartTime(from date: Date = Date()) -> Date {
        EventSchedule.helltideStatus(at: date).nextStartTime
    }

    /// 지옥물결이 현재 활성화 상태인지
    func isActive(at date: Date = Date()) -> Bool {
        EventSchedule.helltideStatus(at: date).isActive
    }

    /// 지옥물결 종료까지 남은 시간 (초), 비활성 상태면 nil
    func getRemainingActiveTime(at date: Date = Date()) -> TimeInterval? {
        EventSchedule.helltideStatus(at: date).activeEndTime?.timeIntervalSince(date)
    }

    /// 다음 지옥물결까지 남은 시간 (초), 활성 상태면 nil
    func getTimeUntilNextStart(at date: Date = Date()) -> TimeInterval? {
        let status = EventSchedule.helltideStatus(at: date)
        return status.isActive ? nil : status.nextStartTime.timeIntervalSince(date)
    }

    /// 다음 `count` 회의 지옥물결 시작 시간
    func getUpcomingStarts(count: Int, from date: Date = Date()) -> [Date] {
        EventSchedule.upcoming(
            count: count,
            after: date,
            anchor: 0,
            interval: EventSchedule.helltideCycleSeconds
        )
    }
}
