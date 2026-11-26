import Foundation

/// 이벤트 스케줄의 단일 기준.
///
/// 앱과 위젯 타깃이 모두 이 파일을 컴파일한다. 위젯에 주기를 따로 복사해 두었다가
/// 월드보스 주기 변경(105분 → 210분)이 위젯에만 빠진 적이 있어, 상수와 계산식은 여기에만 둔다.
///
/// 모든 이벤트는 전 세계 동시에 발생하므로 기기 시간대와 무관하게 Unix 시간으로만 계산한다.
/// 기준값은 helltides.com 스케줄과 대조해 검증했다 (2026-11-26).
nonisolated enum EventSchedule {

    // MARK: - 지옥물결: 매 UTC 정시 시작, 55분 진행 후 5분 휴식

    static let helltideCycleSeconds: TimeInterval = 60 * 60
    static let helltideActiveSeconds: TimeInterval = 55 * 60

    // MARK: - 군단: 25분 주기

    static let legionIntervalSeconds: TimeInterval = 25 * 60
    static let legionAnchorTimestamp: TimeInterval = 1200
    /// 군단 이벤트를 "진행 중"으로 표시하는 시간
    static let legionActiveSeconds: TimeInterval = 4 * 60

    // MARK: - 월드보스: 3시간 30분 주기

    static let worldBossIntervalSeconds: TimeInterval = 210 * 60
    /// 2026-01-06 12:30 UTC
    static let worldBossAnchorTimestamp: TimeInterval = 1_767_702_600

    // MARK: - Helltide

    struct HelltideStatus: Equatable {
        let isActive: Bool
        /// 현재 진행 중인 지옥물결의 종료 시각 (휴식 중이면 nil)
        let activeEndTime: Date?
        /// 다음 지옥물결 시작 시각 (항상 다음 정시)
        let nextStartTime: Date
    }

    static func helltideStatus(at date: Date) -> HelltideStatus {
        let timestamp = date.timeIntervalSince1970
        let cycleStart = floor(timestamp / helltideCycleSeconds) * helltideCycleSeconds
        let isActive = timestamp - cycleStart < helltideActiveSeconds

        return HelltideStatus(
            isActive: isActive,
            activeEndTime: isActive ? Date(timeIntervalSince1970: cycleStart + helltideActiveSeconds) : nil,
            nextStartTime: Date(timeIntervalSince1970: cycleStart + helltideCycleSeconds)
        )
    }

    // MARK: - Legion

    static func nextLegion(after date: Date) -> Date {
        nextOccurrence(after: date, anchor: legionAnchorTimestamp, interval: legionIntervalSeconds)
    }

    static func isLegionActive(at date: Date) -> Bool {
        let previousStart = nextLegion(after: date).addingTimeInterval(-legionIntervalSeconds)
        return date.timeIntervalSince(previousStart) < legionActiveSeconds
    }

    // MARK: - World Boss

    static func nextWorldBoss(after date: Date) -> Date {
        nextOccurrence(after: date, anchor: worldBossAnchorTimestamp, interval: worldBossIntervalSeconds)
    }

    // MARK: - Shared

    /// `date` 보다 엄격히 이후인 첫 발생 시각.
    /// 발생 시각과 정확히 같은 순간에는 그 회차가 아니라 다음 회차를 돌려준다
    /// (같은 회차를 돌려주면 남은 시간 0초인 "다음 이벤트"가 표시된다).
    static func nextOccurrence(after date: Date, anchor: TimeInterval, interval: TimeInterval) -> Date {
        let elapsed = date.timeIntervalSince1970 - anchor
        let nextIndex = floor(elapsed / interval) + 1
        return Date(timeIntervalSince1970: anchor + nextIndex * interval)
    }

    /// `date` 이후 `count` 회의 발생 시각
    static func upcoming(count: Int, after date: Date, anchor: TimeInterval, interval: TimeInterval) -> [Date] {
        let first = nextOccurrence(after: date, anchor: anchor, interval: interval)
        return (0..<max(0, count)).map { first.addingTimeInterval(TimeInterval($0) * interval) }
    }
}
