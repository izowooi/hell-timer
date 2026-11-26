package com.izowooi.helltimer.domain.calculator

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

// 기준 시각은 helltides.com 실측값 (2026-11-26 12:20 UTC 캡처)
class LegionCalculatorTest {

    private val now = 1795695615L
    private val spawns = listOf(1795696200L, 1795697700L, 1795699200L, 1795700700L)

    @Test
    fun nextEvent_matchesReferenceSpawn() {
        val event = LegionCalculator.getNextEvent(now)

        assertEquals(1795696200L, event.nextEventTime)
        assertEquals(1795696200L - now, event.timeRemaining)
        assertFalse(event.isActive)
    }

    @Test
    fun upcomingEvents_matchReferenceSpawns() {
        assertEquals(spawns, LegionCalculator.getUpcomingEvents(4, now))
    }

    @Test
    fun oneSecondBeforeSpawn_isWaitingForThatSpawn() {
        val event = LegionCalculator.getNextEvent(spawns[0] - 1)

        assertEquals(spawns[0], event.nextEventTime)
        assertEquals(1L, event.timeRemaining)
        assertFalse(event.isActive)
    }

    @Test
    fun exactlyAtSpawn_isActiveAndCountsToFollowingSpawn() {
        val event = LegionCalculator.getNextEvent(spawns[0])

        assertTrue(event.isActive)
        assertEquals(spawns[1], event.nextEventTime)
        assertEquals(1500L, event.timeRemaining)
        assertEquals(1500L, LegionCalculator.getTimeUntilNext(spawns[0]))
        assertEquals(spawns.drop(1), LegionCalculator.getUpcomingEvents(3, spawns[0]))
    }

    @Test
    fun activeForFourMinutesAfterSpawn() {
        assertTrue(LegionCalculator.getNextEvent(spawns[0] + 239).isActive)
        assertFalse(LegionCalculator.getNextEvent(spawns[0] + 240).isActive)
    }
}
