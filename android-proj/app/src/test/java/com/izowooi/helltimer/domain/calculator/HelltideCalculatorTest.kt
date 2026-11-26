package com.izowooi.helltimer.domain.calculator

import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test
import java.util.TimeZone

// 기준 시각은 helltides.com 실측값 (2026-11-26 12:20 UTC 캡처)
class HelltideCalculatorTest {

    private val hourStart = 1795694400L
    private val nextHourStart = 1795698000L
    private val now = 1795695615L

    private val originalTimeZone = TimeZone.getDefault()

    @After
    fun restoreTimeZone() {
        TimeZone.setDefault(originalTimeZone)
    }

    @Test
    fun midHour_isActiveUntilMinute55() {
        val event = HelltideCalculator.getCurrentStatus(now)

        assertTrue(event.isActive)
        assertEquals(nextHourStart, event.nextEventTime)
        assertEquals(3300L - (now - hourStart), event.remainingActiveTime)
        assertNull(HelltideCalculator.getTimeUntilNextStart(now))
    }

    @Test
    fun exactlyAtHourStart_isActiveWithFull55Minutes() {
        val event = HelltideCalculator.getCurrentStatus(hourStart)

        assertTrue(event.isActive)
        assertEquals(3300L, event.remainingActiveTime)
        assertEquals(nextHourStart, event.nextEventTime)
    }

    @Test
    fun lastActiveSecond_is54m59s() {
        val event = HelltideCalculator.getCurrentStatus(hourStart + 54 * 60 + 59)

        assertTrue(event.isActive)
        assertEquals(1L, event.remainingActiveTime)
        assertTrue(HelltideCalculator.isActive(hourStart + 54 * 60 + 59))
    }

    @Test
    fun breakStartsAt55m00s() {
        val breakStart = hourStart + 55 * 60
        val event = HelltideCalculator.getCurrentStatus(breakStart)

        assertFalse(event.isActive)
        assertNull(event.remainingActiveTime)
        assertEquals(nextHourStart, event.nextEventTime)
        assertFalse(HelltideCalculator.isActive(breakStart))
        assertEquals(300L, HelltideCalculator.getTimeUntilNextStart(breakStart))
    }

    @Test
    fun lastBreakSecond_is59m59s() {
        val event = HelltideCalculator.getCurrentStatus(nextHourStart - 1)

        assertFalse(event.isActive)
        assertEquals(nextHourStart, event.nextEventTime)
        assertEquals(1L, HelltideCalculator.getTimeUntilNextStart(nextHourStart - 1))
    }

    @Test
    fun scheduleForNext24Hours_startsAtNextUtcHour() {
        val schedule = HelltideCalculator.getScheduleForNext24Hours(now)

        assertEquals(24, schedule.size)
        assertEquals(List(24) { nextHourStart + it * 3600L }, schedule)
    }

    // 지옥물결은 UTC 정각 기준이라 :30/:45 오프셋 시간대에서도 결과가 같아야 한다
    @Test
    fun result_doesNotDependOnDefaultTimeZone() {
        val breakTime = hourStart + 57 * 60

        for (zoneId in listOf("UTC", "Asia/Seoul", "Asia/Kolkata", "Asia/Kathmandu")) {
            TimeZone.setDefault(TimeZone.getTimeZone(zoneId))

            val active = HelltideCalculator.getCurrentStatus(now)
            assertTrue(zoneId, active.isActive)
            assertEquals(zoneId, nextHourStart, active.nextEventTime)
            assertEquals(zoneId, 2085L, active.remainingActiveTime)

            val onBreak = HelltideCalculator.getCurrentStatus(breakTime)
            assertFalse(zoneId, onBreak.isActive)
            assertEquals(zoneId, nextHourStart, onBreak.nextEventTime)
            assertEquals(zoneId, 180L, HelltideCalculator.getTimeUntilNextStart(breakTime))
            assertEquals(zoneId, nextHourStart, HelltideCalculator.getScheduleForNext24Hours(now).first())
        }
    }
}
