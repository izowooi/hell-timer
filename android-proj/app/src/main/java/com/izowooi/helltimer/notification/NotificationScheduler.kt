package com.izowooi.helltimer.notification

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import com.izowooi.helltimer.data.model.UserSettings
import com.izowooi.helltimer.data.repository.SettingsRepository
import com.izowooi.helltimer.domain.calculator.HelltideCalculator
import com.izowooi.helltimer.domain.calculator.LegionCalculator
import com.izowooi.helltimer.domain.calculator.WorldBossCalculator
import com.izowooi.helltimer.domain.model.EventType
import kotlinx.coroutines.flow.first

class NotificationScheduler(private val context: Context) {

    private val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager

    // 저장된 설정을 기준으로 전체 알람을 다시 잡는다.
    // 예약은 이벤트당 EVENTS_PER_TYPE개까지만 하므로, 알람이 울릴 때마다 호출해서 이어 붙인다.
    suspend fun rescheduleFromSettings() {
        val settings = SettingsRepository(context).settingsFlow.first()
        val minutes = settings.notificationMinutesBefore.toList()

        cancelAllNotifications()
        if (settings.helltideNotificationEnabled) scheduleHelltideNotifications(minutes)
        if (settings.legionNotificationEnabled) scheduleLegionNotifications(minutes)
        if (settings.worldBossNotificationEnabled) scheduleWorldBossNotifications(minutes)
    }

    fun scheduleWorldBossNotifications(minutesBefore: List<Int>) {
        scheduleEvents(EventType.WORLD_BOSS, WorldBossCalculator.getUpcomingEvents(EVENTS_PER_TYPE), minutesBefore)
    }

    fun scheduleLegionNotifications(minutesBefore: List<Int>) {
        scheduleEvents(EventType.LEGION, LegionCalculator.getUpcomingEvents(EVENTS_PER_TYPE), minutesBefore)
    }

    fun scheduleHelltideNotifications(minutesBefore: List<Int>) {
        scheduleEvents(
            EventType.HELLTIDE,
            HelltideCalculator.getScheduleForNext24Hours().take(EVENTS_PER_TYPE),
            minutesBefore
        )
    }

    private fun scheduleEvents(eventType: EventType, upcomingEvents: List<Long>, minutesBefore: List<Int>) {
        upcomingEvents.forEachIndexed { slot, eventTimeSeconds ->
            minutesBefore.forEach { minutes ->
                val notificationTimeMillis = (eventTimeSeconds - minutes * 60) * 1000

                if (notificationTimeMillis > System.currentTimeMillis()) {
                    scheduleAlarm(eventType, notificationTimeMillis, minutes, slot)
                }
            }
        }
    }

    private fun scheduleAlarm(
        eventType: EventType,
        triggerTimeMillis: Long,
        minutesBefore: Int,
        slot: Int
    ) {
        val intent = Intent(context, EventAlarmReceiver::class.java).apply {
            putExtra(EventAlarmReceiver.EXTRA_EVENT_TYPE, eventType.ordinal)
            putExtra(EventAlarmReceiver.EXTRA_MINUTES_BEFORE, minutesBefore)
        }

        val pendingIntent = PendingIntent.getBroadcast(
            context,
            requestCode(eventType, minutesBefore, slot),
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        try {
            alarmManager.setExactAndAllowWhileIdle(
                AlarmManager.RTC_WAKEUP,
                triggerTimeMillis,
                pendingIntent
            )
        } catch (e: SecurityException) {
            // 정확한 알람 권한이 없으면 부정확 알람으로 대체한다. Doze 중에도 울리도록 AllowWhileIdle을 쓴다.
            alarmManager.setAndAllowWhileIdle(
                AlarmManager.RTC_WAKEUP,
                triggerTimeMillis,
                pendingIntent
            )
        }
    }

    fun cancelAllNotifications() {
        EventType.entries.forEach { eventType ->
            UserSettings.availableNotificationMinutes.forEach { minutes ->
                for (slot in 0 until EVENTS_PER_TYPE) {
                    val pendingIntent = PendingIntent.getBroadcast(
                        context,
                        requestCode(eventType, minutes, slot),
                        Intent(context, EventAlarmReceiver::class.java),
                        PendingIntent.FLAG_NO_CREATE or PendingIntent.FLAG_IMMUTABLE
                    )
                    pendingIntent?.let { alarmManager.cancel(it) }
                }
            }
        }
    }

    // 취소할 때 같은 코드를 다시 만들 수 있어야 하므로 트리거 시각이 아니라 (이벤트, 분, 순번)으로 정한다.
    private fun requestCode(eventType: EventType, minutesBefore: Int, slot: Int): Int =
        eventType.ordinal * 10000 + minutesBefore * 100 + slot

    companion object {
        private const val EVENTS_PER_TYPE = 10
    }
}
