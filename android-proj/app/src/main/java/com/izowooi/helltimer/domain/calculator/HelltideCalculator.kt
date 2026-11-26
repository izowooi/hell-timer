package com.izowooi.helltimer.domain.calculator

import com.izowooi.helltimer.domain.model.HelltideEvent

object HelltideCalculator {

    // 지옥물결 활성 시간 (55분)
    const val ACTIVE_DURATION_MINUTES = 55

    // 지옥물결 휴식 시간 (5분)
    const val BREAK_DURATION_MINUTES = 5

    private const val HOUR_SECONDS = 3600L
    private const val ACTIVE_DURATION_SECONDS = ACTIVE_DURATION_MINUTES * 60L

    // 지옥물결은 UTC 정각마다 시작한다. 기기 시간대의 분(minute)을 쓰면
    // :30/:45 오프셋 시간대(인도, 네팔 등)에서 어긋나므로 epoch 초로만 계산한다.
    private fun secondsIntoHour(currentTimeSeconds: Long): Long =
        Math.floorMod(currentTimeSeconds, HOUR_SECONDS)

    fun getCurrentStatus(currentTimeSeconds: Long = System.currentTimeMillis() / 1000): HelltideEvent {
        val secondsIntoHour = secondsIntoHour(currentTimeSeconds)
        val isActive = secondsIntoHour < ACTIVE_DURATION_SECONDS

        return HelltideEvent(
            nextEventTime = getNextHourStart(currentTimeSeconds),
            isActive = isActive,
            remainingActiveTime = if (isActive) ACTIVE_DURATION_SECONDS - secondsIntoHour else null
        )
    }

    private fun getNextHourStart(currentTimeSeconds: Long): Long =
        currentTimeSeconds - secondsIntoHour(currentTimeSeconds) + HOUR_SECONDS

    fun isActive(currentTimeSeconds: Long = System.currentTimeMillis() / 1000): Boolean =
        secondsIntoHour(currentTimeSeconds) < ACTIVE_DURATION_SECONDS

    fun getTimeUntilNextStart(currentTimeSeconds: Long = System.currentTimeMillis() / 1000): Long? {
        if (isActive(currentTimeSeconds)) return null
        return getNextHourStart(currentTimeSeconds) - currentTimeSeconds
    }

    fun getScheduleForNext24Hours(currentTimeSeconds: Long = System.currentTimeMillis() / 1000): List<Long> {
        val events = mutableListOf<Long>()
        var nextStart = getNextHourStart(currentTimeSeconds)

        repeat(24) {
            events.add(nextStart)
            nextStart += HOUR_SECONDS
        }

        return events
    }
}
