//
//  MediumWidgetView.swift
//  HellTimerWidget
//
//  Medium 위젯 뷰 - 3가지 이벤트 모두 표시
//

import SwiftUI
import WidgetKit

struct MediumWidgetView: View {
    let entry: HellTimerWidgetEntry

    var body: some View {
        ZStack {
            ContainerRelativeShape()
                .fill(Color(.systemBackground))

            HStack(spacing: 0) {
                // 지옥물결
                EventColumn(
                    iconName: "flame.fill",
                    title: String(localized: "event.helltide"),
                    color: Color(red: 1.0, green: 0.27, blue: 0.27),
                    isActive: entry.helltide.isActive,
                    countdown: entry.countdown(to: entry.helltideCountdownTarget),
                    subtitleText: entry.helltide.isActive ? String(localized: "status.endsIn") : nextTimeString(entry.helltide.nextStartTime)
                )

                Divider()
                    .padding(.vertical, 12)

                // 군단
                EventColumn(
                    iconName: "person.3.fill",
                    title: String(localized: "event.legion"),
                    color: Color(red: 0.6, green: 0.27, blue: 1.0),
                    isActive: false,
                    countdown: entry.countdown(to: entry.nextLegionTime),
                    subtitleText: nextTimeString(entry.nextLegionTime)
                )

                Divider()
                    .padding(.vertical, 12)

                // 월드보스
                EventColumn(
                    iconName: "crown.fill",
                    title: String(localized: "event.worldBoss"),
                    color: Color(red: 1.0, green: 0.53, blue: 0.0),
                    isActive: false,
                    countdown: entry.countdown(to: entry.nextWorldBossTime),
                    subtitleText: nextTimeString(entry.nextWorldBossTime)
                )
            }
            .padding(.horizontal, 8)
        }
    }

    // MARK: - Helpers


    private func nextTimeString(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: date)
    }
}

// MARK: - Event Column

struct EventColumn: View {
    let iconName: String
    let title: String
    let color: Color
    let isActive: Bool
    let countdown: ClosedRange<Date>
    let subtitleText: String

    var body: some View {
        VStack(spacing: 6) {
            // 아이콘
            Image(systemName: iconName)
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(color)

            // 타이틀
            Text(title)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(.secondary)

            // 활성 상태 뱃지
            if isActive {
                Text(String(localized: "status.inProgress"))
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(
                        Capsule()
                            .fill(.green)
                    )
            }

            Spacer()

            // 타이머
            Text(timerInterval: countdown, countsDown: true)
                .font(.system(size: 18, weight: .bold, design: .monospaced))
                .foregroundStyle(.primary)
                .multilineTextAlignment(.center)
                .lineLimit(1)
                .minimumScaleFactor(0.6)

            // 서브타이틀
            Text(subtitleText)
                .font(.system(size: 10))
                .foregroundStyle(.tertiary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
    }
}

// MARK: - Preview

#Preview("Medium Widget", as: .systemMedium) {
    SanctuaryWidget()
} timeline: {
    HellTimerWidgetEntry.placeholder
}
