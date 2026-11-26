package com.izowooi.helltimer.widget

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import com.izowooi.helltimer.domain.calculator.HelltideCalculator
import com.izowooi.helltimer.domain.calculator.LegionCalculator
import com.izowooi.helltimer.domain.calculator.WorldBossCalculator

object WidgetRefreshScheduler {

    private const val REQUEST_CODE = 99999

    fun scheduleNextRefresh(context: Context) {
        val currentTime = System.currentTimeMillis() / 1000

        val preRefreshBuffer = 3L
        val nextTimes = mutableListOf<Long>()

        // Helltide: next activation or next deactivation (+ pre-refresh buffer)
        val helltide = HelltideCalculator.getCurrentStatus(currentTime)
        if (helltide.isActive && helltide.remainingActiveTime != null) {
            val deactivationTime = currentTime + helltide.remainingActiveTime
            nextTimes.add(deactivationTime)
            nextTimes.add(deactivationTime - preRefreshBuffer)
        }
        nextTimes.add(helltide.nextEventTime)
        nextTimes.add(helltide.nextEventTime - preRefreshBuffer)

        // Legion: next event start, and end of the current event (so the LIVE label is cleared)
        val legion = LegionCalculator.getNextEvent(currentTime)
        nextTimes.add(legion.nextEventTime)
        if (legion.isActive) {
            nextTimes.add(
                legion.nextEventTime - LegionCalculator.INTERVAL_SECONDS + LegionCalculator.EVENT_DURATION_SECONDS
            )
        }

        // WorldBoss: next event start
        nextTimes.add(WorldBossCalculator.getNextEvent(currentTime).nextEventTime)

        val nextRefreshEpoch = nextTimes.filter { it > currentTime }.minOrNull() ?: return

        val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val intent = Intent(context, WidgetRefreshReceiver::class.java)
        val pendingIntent = PendingIntent.getBroadcast(
            context, REQUEST_CODE, intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        try {
            alarmManager.setExactAndAllowWhileIdle(
                AlarmManager.RTC_WAKEUP,
                nextRefreshEpoch * 1000,
                pendingIntent
            )
        } catch (e: SecurityException) {
            // 정확한 알람 권한이 없을 때: Doze 중에도 갱신되도록 AllowWhileIdle을 쓴다
            alarmManager.setAndAllowWhileIdle(
                AlarmManager.RTC_WAKEUP,
                nextRefreshEpoch * 1000,
                pendingIntent
            )
        }
    }
}
