package com.example.sakina

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/**
 * Fires overlay reminders and re-arms the next one. Also receives boot, app
 * update and clock changes, which only re-arm.
 */
class SalawatReminderReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == SalawatReminders.ACTION_FIRE) SalawatReminders.fire(context)
        SalawatReminders.scheduleNext(context)
    }
}
