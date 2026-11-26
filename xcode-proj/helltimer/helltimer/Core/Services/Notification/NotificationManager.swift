//
//  NotificationManager.swift
//  helltimer
//
//  로컬 알림 관리자
//

import Foundation
import UserNotifications
import Combine

/// 알림 관리자
@MainActor
final class NotificationManager: ObservableObject {

    // MARK: - Singleton

    static let shared = NotificationManager()

    // MARK: - Published Properties

    @Published private(set) var authorizationStatus: UNAuthorizationStatus = .notDetermined
    @Published private(set) var pendingNotifications: [UNNotificationRequest] = []

    // MARK: - Private Properties

    private let notificationCenter = UNUserNotificationCenter.current()
    private let settingsRepository: SettingsRepository

    // MARK: - Notification Identifiers

    private enum NotificationIdentifier {
        static let helltidePrefix = "helltide_"
        static let legionPrefix = "legion_"
        static let worldBossPrefix = "worldboss_"

        static func helltide(minutesBefore: Int) -> String {
            "\(helltidePrefix)\(minutesBefore)"
        }

        static func legion(minutesBefore: Int) -> String {
            "\(legionPrefix)\(minutesBefore)"
        }

        static func worldBoss(minutesBefore: Int) -> String {
            "\(worldBossPrefix)\(minutesBefore)"
        }
    }

    // MARK: - Initialization

    private init(settingsRepository: SettingsRepository = .shared) {
        self.settingsRepository = settingsRepository
        Task {
            await checkAuthorizationStatus()
        }
    }

    // MARK: - Authorization

    /// 알림 권한 상태 확인
    func checkAuthorizationStatus() async {
        let settings = await notificationCenter.notificationSettings()
        authorizationStatus = settings.authorizationStatus
    }

    /// 알림 권한 요청
    func requestAuthorization() async -> Bool {
        do {
            let granted = try await notificationCenter.requestAuthorization(
                options: [.alert, .sound, .badge]
            )

            await checkAuthorizationStatus()
            return granted
        } catch {
            print("Notification authorization error: \(error)")
            return false
        }
    }

    /// 알림이 허용되었는지 확인
    var isAuthorized: Bool {
        authorizationStatus == .authorized
    }

    // MARK: - Schedule Notifications

    /// 모든 알림 스케줄 업데이트
    func updateAllNotifications() async {
        // 기존 알림 모두 제거
        await removeAllNotifications()

        let settings = settingsRepository.settings

        // 알림이 하나도 활성화되지 않았으면 중단
        guard settings.hasAnyNotificationEnabled else { return }

        // 권한 확인
        guard isAuthorized else {
            print("Notification not authorized")
            return
        }

        var planned: [PlannedNotification] = []
        let minutesBefore = settings.notificationMinutesBefore

        if settings.helltideNotificationEnabled {
            planned += plan(
                eventTimes: HelltideCalculator.shared.getUpcomingStarts(count: Self.maxPendingNotifications),
                minutesBefore: minutesBefore,
                identifierPrefix: NotificationIdentifier.helltidePrefix,
                category: "HELLTIDE",
                title: String(localized: "notification.helltide.title"),
                nowBody: String(localized: "notification.startsNow"),
                bodyPrefix: String(localized: "notification.startsInMinutesPrefix"),
                bodySuffix: String(localized: "notification.startsInMinutesSuffix")
            )
        }

        if settings.legionNotificationEnabled {
            planned += plan(
                eventTimes: LegionCalculator.shared.getUpcomingEvents(count: Self.maxPendingNotifications),
                minutesBefore: minutesBefore,
                identifierPrefix: NotificationIdentifier.legionPrefix,
                category: "LEGION",
                title: String(localized: "notification.legion.title"),
                nowBody: String(localized: "notification.startsNow"),
                bodyPrefix: String(localized: "notification.startsInMinutesPrefix"),
                bodySuffix: String(localized: "notification.startsInMinutesSuffix")
            )
        }

        if settings.worldBossNotificationEnabled {
            planned += plan(
                eventTimes: WorldBossCalculator.shared.getUpcomingEvents(count: Self.maxPendingNotifications),
                minutesBefore: minutesBefore,
                identifierPrefix: NotificationIdentifier.worldBossPrefix,
                category: "WORLDBOSS",
                title: String(localized: "notification.worldBoss.title"),
                nowBody: String(localized: "notification.spawnsNow"),
                bodyPrefix: String(localized: "notification.spawnsInMinutesPrefix"),
                bodySuffix: String(localized: "notification.spawnsInMinutesSuffix")
            )
        }

        // 가장 임박한 알림부터 한도까지만 등록한다. 이벤트 종류와 무관하게 같은 시간 범위를 덮는다.
        let now = Date()
        let toSchedule = planned
            .filter { $0.fireDate > now }
            .sorted { $0.fireDate < $1.fireDate }
            .prefix(Self.maxPendingNotifications)

        for notification in toSchedule {
            let trigger = UNTimeIntervalNotificationTrigger(
                timeInterval: max(1, notification.fireDate.timeIntervalSinceNow),
                repeats: false
            )
            let request = UNNotificationRequest(
                identifier: notification.identifier,
                content: notification.content,
                trigger: trigger
            )

            do {
                try await notificationCenter.add(request)
            } catch {
                print("Failed to schedule notification \(notification.identifier): \(error)")
            }
        }

        // 대기 중인 알림 목록 업데이트
        await updatePendingNotifications()
    }

    // MARK: - Planning

    /// iOS 는 앱당 대기 알림을 64개까지만 유지하고 초과분은 조용히 버린다.
    private static let maxPendingNotifications = 60

    private struct PlannedNotification {
        let identifier: String
        let fireDate: Date
        let content: UNMutableNotificationContent
    }

    private func plan(
        eventTimes: [Date],
        minutesBefore: [Int],
        identifierPrefix: String,
        category: String,
        title: String,
        nowBody: String,
        bodyPrefix: String,
        bodySuffix: String
    ) -> [PlannedNotification] {
        eventTimes.flatMap { eventTime in
            minutesBefore.map { minutes in
                let content = UNMutableNotificationContent()
                content.title = title
                content.body = minutes == 0 ? nowBody : "\(bodyPrefix)\(minutes)\(bodySuffix)"
                content.sound = .default
                content.categoryIdentifier = category

                return PlannedNotification(
                    identifier: "\(identifierPrefix)\(Int(eventTime.timeIntervalSince1970))_\(minutes)",
                    fireDate: eventTime.addingTimeInterval(-TimeInterval(minutes * 60)),
                    content: content
                )
            }
        }
    }

    // MARK: - Remove Notifications

    /// 모든 알림 제거
    func removeAllNotifications() async {
        notificationCenter.removeAllPendingNotificationRequests()
        notificationCenter.removeAllDeliveredNotifications()
    }

    /// 특정 이벤트 타입의 알림만 제거
    func removeNotifications(for eventType: EventType) async {
        let prefix: String
        switch eventType {
        case .helltide:
            prefix = NotificationIdentifier.helltidePrefix
        case .legion:
            prefix = NotificationIdentifier.legionPrefix
        case .worldBoss:
            prefix = NotificationIdentifier.worldBossPrefix
        }

        let pending = await notificationCenter.pendingNotificationRequests()
        let identifiersToRemove = pending
            .filter { $0.identifier.hasPrefix(prefix) }
            .map { $0.identifier }

        notificationCenter.removePendingNotificationRequests(withIdentifiers: identifiersToRemove)
    }

    // MARK: - Pending Notifications

    /// 대기 중인 알림 목록 업데이트
    func updatePendingNotifications() async {
        pendingNotifications = await notificationCenter.pendingNotificationRequests()
    }

    /// 대기 중인 알림 수
    var pendingCount: Int {
        pendingNotifications.count
    }
}

// MARK: - Convenience Extensions

extension NotificationManager {
    /// 설정 변경 시 알림 업데이트
    func onSettingsChanged() {
        Task {
            await updateAllNotifications()
        }
    }

    /// 앱 포그라운드 진입 시 호출
    func onAppBecomeActive() {
        Task {
            await checkAuthorizationStatus()
            await updateAllNotifications()
        }
    }
}
