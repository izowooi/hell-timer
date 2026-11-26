package com.izowooi.helltimer.domain.calculator

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Test

// 기준 시각은 helltides.com 실측값 (2026-11-26 12:20 UTC 캡처)
class WorldBossCalculatorTest {

    private val now = 1795695615L
    private val spawns = listOf(1795699800L, 1795712400L, 1795725000L, 1795737600L, 1795750200L)

    @Test
    fun nextEvent_matchesReferenceSpawn() {
        val event = WorldBossCalculator.getNextEvent(now)

        assertEquals(1795699800L, event.nextEventTime)
        assertEquals(1795699800L - now, event.timeRemaining)
        assertFalse(event.isActive)
    }

    @Test
    fun upcomingEvents_matchReferenceSpawns() {
        assertEquals(spawns, WorldBossCalculator.getUpcomingEvents(5, now))
    }

    @Test
    fun interval_is210Minutes() {
        val events = WorldBossCalculator.getUpcomingEvents(2, now)

        assertEquals(210 * 60L, events[1] - events[0])
        assertEquals(12600L, WorldBossCalculator.INTERVAL_SECONDS)
    }

    @Test
    fun oneSecondBeforeSpawn_pointsAtThatSpawn() {
        val event = WorldBossCalculator.getNextEvent(spawns[0] - 1)

        assertEquals(spawns[0], event.nextEventTime)
        assertEquals(1L, event.timeRemaining)
    }

    @Test
    fun exactlyAtSpawn_rollsOverToFollowingSpawn() {
        val event = WorldBossCalculator.getNextEvent(spawns[0])

        assertEquals(spawns[1], event.nextEventTime)
        assertEquals(12600L, event.timeRemaining)
        assertEquals(12600L, WorldBossCalculator.getTimeUntilNext(spawns[0]))
        assertEquals(spawns.drop(1), WorldBossCalculator.getUpcomingEvents(4, spawns[0]))
    }

    @Test
    fun oneSecondAfterSpawn_pointsAtFollowingSpawn() {
        val event = WorldBossCalculator.getNextEvent(spawns[0] + 1)

        assertEquals(spawns[1], event.nextEventTime)
        assertEquals(12599L, event.timeRemaining)
    }
}
