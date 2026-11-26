package com.izowooi.helltimer.domain.calculator

import com.izowooi.helltimer.domain.model.WorldBossEvent

object WorldBossCalculator {

    const val INTERVAL_MINUTES = 210
    const val INTERVAL_SECONDS = 210L * 60  // 12600

    // UTC 기반 고정 앵커 타임스탬프 (2026-01-06 12:30 UTC = 21:30 KST)
    const val ANCHOR_TIMESTAMP = 1767702600L

    fun getNextEvent(currentTimeSeconds: Long = System.currentTimeMillis() / 1000): WorldBossEvent {
        val nextEventTime = calculateNextEventTime(currentTimeSeconds)
        val timeRemaining = maxOf(0L, nextEventTime - currentTimeSeconds)

        return WorldBossEvent(
            nextEventTime = nextEventTime,
            isActive = false,
            timeRemaining = timeRemaining
        )
    }

    // 정각(스폰 시각)에는 그 스폰이 아니라 다음 스폰을 가리킨다.
    // ceil로 계산하면 정각에 남은 시간이 0이 되어, 정각에 갱신되는 위젯이 00:00에서 멈춘다.
    private fun calculateNextEventTime(currentTimeSeconds: Long): Long {
        val elapsed = currentTimeSeconds - ANCHOR_TIMESTAMP
        val cyclesStarted = Math.floorDiv(elapsed, INTERVAL_SECONDS) + 1
        return ANCHOR_TIMESTAMP + (cyclesStarted * INTERVAL_SECONDS)
    }

    fun getUpcomingEvents(count: Int, currentTimeSeconds: Long = System.currentTimeMillis() / 1000): List<Long> {
        val events = mutableListOf<Long>()
        var nextEvent = calculateNextEventTime(currentTimeSeconds)

        repeat(count) {
            events.add(nextEvent)
            nextEvent += INTERVAL_SECONDS
        }

        return events
    }

    fun getTimeUntilNext(currentTimeSeconds: Long = System.currentTimeMillis() / 1000): Long {
        val nextEventTime = calculateNextEventTime(currentTimeSeconds)
        return maxOf(0L, nextEventTime - currentTimeSeconds)
    }
}
