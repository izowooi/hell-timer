import Foundation

/// 월드보스 시간 계산기
/// - 210분 (3시간 30분) 주기, 전 세계 동시 발생 (계산식은 `EventSchedule`)
final class WorldBossCalculator {

    // MARK: - Constants

    static let intervalMinutes = 210
    static let intervalSeconds = EventSchedule.worldBossIntervalSeconds
    static let anchorTimestamp = EventSchedule.worldBossAnchorTimestamp

    // MARK: - Singleton

    static let shared = WorldBossCalculator()

    private init() {}

    // MARK: - Public Methods

    /// 다음 월드보스 이벤트
    func getNextEvent(at date: Date = Date()) -> WorldBossEvent {
        let nextEventTime = EventSchedule.nextWorldBoss(after: date)

        return WorldBossEvent(
            nextEventTime: nextEventTime,
            isActive: false,
            timeRemaining: nextEventTime.timeIntervalSince(date)
        )
    }

    /// 다음 월드보스까지 남은 시간 (초)
    func getTimeUntilNext(at date: Date = Date()) -> TimeInterval {
        EventSchedule.nextWorldBoss(after: date).timeIntervalSince(date)
    }

    /// 다음 `count` 회의 월드보스 스폰 시간
    func getUpcomingEvents(count: Int, from date: Date = Date()) -> [Date] {
        EventSchedule.upcoming(
            count: count,
            after: date,
            anchor: EventSchedule.worldBossAnchorTimestamp,
            interval: EventSchedule.worldBossIntervalSeconds
        )
    }
}
