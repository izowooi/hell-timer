package com.izowooi.helltimer.notification

import android.app.AlarmManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import com.izowooi.helltimer.widget.WidgetRefreshScheduler
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch

// 알람이 사라지거나 예약 방식이 바뀌는 시점(재부팅, 앱 업데이트, 정확한 알람 권한 허용)에 다시 예약한다.
class BootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            Intent.ACTION_BOOT_COMPLETED,
            Intent.ACTION_MY_PACKAGE_REPLACED,
            AlarmManager.ACTION_SCHEDULE_EXACT_ALARM_PERMISSION_STATE_CHANGED -> Unit
            else -> return
        }

        WidgetRefreshScheduler.scheduleNextRefresh(context)

        val pendingResult = goAsync()
        CoroutineScope(Dispatchers.Default).launch {
            try {
                NotificationScheduler(context).rescheduleFromSettings()
            } finally {
                pendingResult.finish()
            }
        }
    }
}
