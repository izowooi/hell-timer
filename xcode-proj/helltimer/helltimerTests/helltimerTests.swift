//
//  helltimerTests.swift
//  helltimerTests
//
//  Created by izowooi on 1/2/26.
//

import Testing
import Foundation
@testable import helltimer

// MARK: - 실제 스케줄 대조 (helltides.com, 2026-11-26 12:20:15 UTC 수집)

struct ReferenceScheduleTests {

    /// 수집 시각
    static let capturedAt = Date(timeIntervalSince1970: 1_795_695_615)

    static func timestamps(_ dates: [Date]) -> [Int] {
        dates.map { Int($0.timeIntervalSince1970) }
    }

    @Test("월드보스 - 실제 스폰 시각과 일치")
    func worldBossMatchesReference() {
        let events = WorldBossCalculator.shared.getUpcomingEvents(count: 5, from: Self.capturedAt)
        #expect(Self.timestamps(events) == [1_795_699_800, 1_795_712_400, 1_795_725_000, 1_795_737_600, 1_795_750_200])
    }

    @Test("군단 - 실제 시작 시각과 일치")
    func legionMatchesReference() {
        let events = LegionCalculator.shared.getUpcomingEvents(count: 4, from: Self.capturedAt)
        #expect(Self.timestamps(events) == [1_795_696_200, 1_795_697_700, 1_795_699_200, 1_795_700_700])
    }

    @Test("지옥물결 - 실제 시작 시각과 일치")
    func helltideMatchesReference() {
        let status = EventSchedule.helltideStatus(at: Self.capturedAt)
        #expect(status.isActive)
        #expect(status.activeEndTime == Date(timeIntervalSince1970: 1_795_694_400 + 55 * 60))
        #expect(status.nextStartTime == Date(timeIntervalSince1970: 1_795_698_000))

        let starts = HelltideCalculator.shared.getUpcomingStarts(count: 3, from: Self.capturedAt)
        #expect(Self.timestamps(starts) == [1_795_698_000, 1_795_701_600, 1_795_705_200])
    }

    @Test("지옥물결 - 55분 경계")
    func helltideBoundaries() {
        let hourStart: TimeInterval = 1_795_694_400

        let lastActiveSecond = EventSchedule.helltideStatus(at: Date(timeIntervalSince1970: hourStart + 3299))
        #expect(lastActiveSecond.isActive)
        #expect(HelltideCalculator.shared.getRemainingActiveTime(at: Date(timeIntervalSince1970: hourStart + 3299)) == 1)

        let breakStart = EventSchedule.helltideStatus(at: Date(timeIntervalSince1970: hourStart + 3300))
        #expect(!breakStart.isActive)
        #expect(breakStart.activeEndTime == nil)
        #expect(breakStart.nextStartTime == Date(timeIntervalSince1970: hourStart + 3600))

        let exactStart = HelltideCalculator.shared.getCurrentStatus(at: Date(timeIntervalSince1970: hourStart))
        #expect(exactStart.isActive)
        #expect(exactStart.remainingActiveTime == 3300)
    }

    @Test("스폰 시각 정각에는 다음 회차를 가리킨다")
    func exactSpawnTimeReturnsFollowingOccurrence() {
        let spawn = Date(timeIntervalSince1970: 1_795_699_800)
        #expect(EventSchedule.nextWorldBoss(after: spawn) == spawn.addingTimeInterval(210 * 60))
        #expect(EventSchedule.nextWorldBoss(after: spawn.addingTimeInterval(-1)) == spawn)

        let legion = Date(timeIntervalSince1970: 1_795_696_200)
        #expect(EventSchedule.nextLegion(after: legion) == legion.addingTimeInterval(25 * 60))
    }

    @Test("군단 - 시작 후 4분간 진행 중")
    func legionActiveWindow() {
        let start = Date(timeIntervalSince1970: 1_795_696_200)
        #expect(EventSchedule.isLegionActive(at: start))
        #expect(EventSchedule.isLegionActive(at: start.addingTimeInterval(239)))
        #expect(!EventSchedule.isLegionActive(at: start.addingTimeInterval(240)))
        #expect(!EventSchedule.isLegionActive(at: start.addingTimeInterval(-1)))
    }
}

// MARK: - Helltide Calculator Tests

struct HelltideCalculatorTests {

    @Test("지옥물결 - 정각에 활성화")
    func helltideActiveAtTopOfHour() {
        // Given: 정각 (0분)
        let calendar = Calendar.current
        var components = calendar.dateComponents([.year, .month, .day, .hour], from: Date())
        components.minute = 0
        components.second = 0
        let testDate = calendar.date(from: components)!

        // When
        let status = HelltideCalculator.shared.getCurrentStatus(at: testDate)

        // Then
        #expect(status.isActive == true)
        #expect(status.remainingActiveTime != nil)
    }

    @Test("지옥물결 - 54분에 활성화")
    func helltideActiveAt54Minutes() {
        // Given: 54분
        let calendar = Calendar.current
        var components = calendar.dateComponents([.year, .month, .day, .hour], from: Date())
        components.minute = 54
        components.second = 0
        let testDate = calendar.date(from: components)!

        // When
        let status = HelltideCalculator.shared.getCurrentStatus(at: testDate)

        // Then
        #expect(status.isActive == true)
    }

    @Test("지옥물결 - 55분에 비활성화")
    func helltideInactiveAt55Minutes() {
        // Given: 55분
        let calendar = Calendar.current
        var components = calendar.dateComponents([.year, .month, .day, .hour], from: Date())
        components.minute = 55
        components.second = 0
        let testDate = calendar.date(from: components)!

        // When
        let status = HelltideCalculator.shared.getCurrentStatus(at: testDate)

        // Then
        #expect(status.isActive == false)
        #expect(status.remainingActiveTime == nil)
    }

    @Test("지옥물결 - 59분에 비활성화")
    func helltideInactiveAt59Minutes() {
        // Given: 59분
        let calendar = Calendar.current
        var components = calendar.dateComponents([.year, .month, .day, .hour], from: Date())
        components.minute = 59
        components.second = 0
        let testDate = calendar.date(from: components)!

        // When
        let status = HelltideCalculator.shared.getCurrentStatus(at: testDate)

        // Then
        #expect(status.isActive == false)
    }

    @Test("지옥물결 - 남은 시간 계산")
    func helltideRemainingTimeCalculation() {
        // Given: 30분
        let calendar = Calendar.current
        var components = calendar.dateComponents([.year, .month, .day, .hour], from: Date())
        components.minute = 30
        components.second = 0
        let testDate = calendar.date(from: components)!

        // When
        let remaining = HelltideCalculator.shared.getRemainingActiveTime(at: testDate)

        // Then: 55분 - 30분 = 25분 (실제로는 54-30 = 24분 + 60초)
        #expect(remaining != nil)
        // 약 24분 정도 남아야 함
        if let remaining = remaining {
            #expect(remaining > 23 * 60)
            #expect(remaining < 26 * 60)
        }
    }

    @Test("지옥물결 - 다음 시작 시간은 정각")
    func helltideNextStartIsTopOfHour() {
        // Given
        let testDate = Date()

        // When
        let nextStart = HelltideCalculator.shared.getNextStartTime(from: testDate)

        // Then: 다음 시작은 정각
        let calendar = Calendar.current
        let minutes = calendar.component(.minute, from: nextStart)
        let seconds = calendar.component(.second, from: nextStart)

        #expect(minutes == 0)
        #expect(seconds == 0)
    }
}

// MARK: - Legion Calculator Tests

struct LegionCalculatorTests {

    @Test("군단 - 25분 주기 계산")
    func legionIntervalIs25Minutes() {
        // Given
        let testDate = Date()

        // When
        let events = LegionCalculator.shared.getUpcomingEvents(count: 3, from: testDate)

        // Then: 각 이벤트 간격이 25분
        #expect(events.count == 3)

        if events.count >= 2 {
            let interval1 = events[1].timeIntervalSince(events[0])
            #expect(abs(interval1 - 25 * 60) < 1) // 25분 (오차 1초 허용)
        }

        if events.count >= 3 {
            let interval2 = events[2].timeIntervalSince(events[1])
            #expect(abs(interval2 - 25 * 60) < 1)
        }
    }

    @Test("군단 - 다음 이벤트 계산")
    func legionNextEvent() {
        // Given
        let testDate = Date()

        // When
        let event = LegionCalculator.shared.getNextEvent(at: testDate)

        // Then: 다음 이벤트는 25분 이내
        let timeUntilNext = event.nextEventTime.timeIntervalSince(testDate)
        #expect(timeUntilNext >= 0)
        #expect(timeUntilNext <= 25 * 60)
    }
}

// MARK: - World Boss Calculator Tests

struct WorldBossCalculatorTests {

    @Test("월드보스 - 210분 주기")
    func worldBossIntervalIs210Minutes() {
        // Given
        let testDate = Date()

        // When
        let events = WorldBossCalculator.shared.getUpcomingEvents(count: 2, from: testDate)

        // Then: 간격이 210분
        #expect(events.count == 2)

        if events.count >= 2 {
            let interval = events[1].timeIntervalSince(events[0])
            #expect(abs(interval - 210 * 60) < 1)
        }
    }

    @Test("월드보스 - 다음 이벤트 계산")
    func worldBossNextEvent() {
        // Given
        let testDate = Date()

        // When
        let event = WorldBossCalculator.shared.getNextEvent(at: testDate)

        // Then: 다음 이벤트는 210분 이내
        let timeUntilNext = event.nextEventTime.timeIntervalSince(testDate)
        #expect(timeUntilNext >= 0)
        #expect(timeUntilNext <= 210 * 60)
    }

    @Test("월드보스 - 고정 앵커 기반 계산")
    func worldBossFixedAnchorCalculation() {
        // Given: UTC 기반 고정 앵커 (2026-01-06 12:30 UTC = 21:30 KST)
        let anchorTimestamp: TimeInterval = 1767702600

        // When
        let event = WorldBossCalculator.shared.getNextEvent()

        // Then: 고정 앵커 기준 210분 주기로 계산됨
        let nextTimestamp = event.nextEventTime.timeIntervalSince1970
        let elapsed = nextTimestamp - anchorTimestamp

        // 다음 이벤트는 앵커의 배수 시점이어야 함
        let remainder = elapsed.truncatingRemainder(dividingBy: 210 * 60)
        #expect(abs(remainder) < 1) // 오차 1초 이내
    }
}

// MARK: - User Settings Tests

struct UserSettingsTests {

    @Test("설정 - 기본값")
    func defaultSettings() {
        // Given
        let settings = UserSettings.default

        // Then
        #expect(settings.helltideNotificationEnabled == false)
        #expect(settings.legionNotificationEnabled == false)
        #expect(settings.worldBossNotificationEnabled == false)
        #expect(settings.notificationMinutesBefore == [5])
    }

    @Test("설정 - 알림 활성화 체크")
    func hasAnyNotificationEnabled() {
        // Given
        var settings = UserSettings.default

        // Then: 기본값은 모두 비활성화
        #expect(settings.hasAnyNotificationEnabled == false)

        // When: 하나 활성화
        settings.helltideNotificationEnabled = true

        // Then
        #expect(settings.hasAnyNotificationEnabled == true)
    }
}

// MARK: - Event Type Tests

struct EventTypeTests {

    @Test("이벤트 타입 - 표시 이름")
    func displayNames() {
        #expect(EventType.helltide.displayName == "지옥물결")
        #expect(EventType.legion.displayName == "군단")
        #expect(EventType.worldBoss.displayName == "월드보스")
    }

    @Test("이벤트 타입 - 아이콘 이름")
    func iconNames() {
        #expect(EventType.helltide.iconName == "flame.fill")
        #expect(EventType.legion.iconName == "person.3.fill")
        #expect(EventType.worldBoss.iconName == "crown.fill")
    }

    @Test("이벤트 타입 - 주기")
    func intervals() {
        #expect(EventType.helltide.intervalSeconds == 60 * 60)
        #expect(EventType.legion.intervalSeconds == 25 * 60)
        #expect(EventType.worldBoss.intervalSeconds == 210 * 60)
    }
}
