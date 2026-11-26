package com.izowooi.helltimer.widget

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import androidx.glance.appwidget.GlanceAppWidgetManager
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch

class WidgetRefreshReceiver : BroadcastReceiver() {

    override fun onReceive(context: Context, intent: Intent) {
        val pendingResult = goAsync()
        CoroutineScope(Dispatchers.Default).launch {
            try {
                val manager = GlanceAppWidgetManager(context)

                val worldBossIds = manager.getGlanceIds(WorldBossWidget::class.java)
                val hellTimerIds = manager.getGlanceIds(HellTimerWidget::class.java)

                for (id in worldBossIds) {
                    WorldBossWidget().update(context, id)
                }
                for (id in hellTimerIds) {
                    HellTimerWidget().update(context, id)
                }

                // 위젯이 하나도 없으면 갱신 알람을 이어가지 않는다 (위젯 추가/업데이트 시 Receiver에서 다시 시작)
                if (worldBossIds.isNotEmpty() || hellTimerIds.isNotEmpty()) {
                    WidgetRefreshScheduler.scheduleNextRefresh(context)
                }
            } finally {
                pendingResult.finish()
            }
        }
    }
}
