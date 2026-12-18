package com.example.sakina

import android.Manifest
import android.app.AlarmManager
import android.app.KeyguardManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.content.pm.PackageManager
import android.media.AudioAttributes
import android.media.AudioManager
import android.media.RingtoneManager
import android.os.Build
import android.os.PowerManager
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager
import android.provider.Settings
import java.time.LocalDateTime
import java.time.ZoneId

/**
 * Salawat reminders shown as the floating overlay ("display over other apps").
 *
 * The Dart side hands over the weekly slots and the reminder copy; they are
 * kept here so the alarm can fire with the app closed. Only the next slot is
 * armed at a time, and each firing arms the one after it, so there is no cap
 * on how many reminders a week can hold. When the overlay can't be shown
 * (permission revoked, screen off or locked) the reminder is posted as a
 * notification instead.
 */
object SalawatReminders {
    private const val PREFS = "salawat_overlay_reminders"
    private const val NOTIFICATION_ID = 7001
    const val ACTION_FIRE = "com.example.sakina.SALAWAT_REMINDER"

    private fun prefs(context: Context): SharedPreferences =
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    /** [slots] is flattened `[weekday, minutes, …]`, weekday 1 = Monday … 7 = Sunday. */
    fun save(
        context: Context,
        slots: List<Int>,
        title: String,
        body: String,
        channelId: String,
        channelName: String,
        sound: Boolean,
        vibration: Boolean,
    ) {
        prefs(context).edit()
            .putString("slots", slots.joinToString(","))
            .putString("title", title)
            .putString("body", body)
            .putString("channelId", channelId)
            .putString("channelName", channelName)
            .putBoolean("sound", sound)
            .putBoolean("vibration", vibration)
            .apply()
    }

    fun clear(context: Context) {
        prefs(context).edit().clear().apply()
        context.getSystemService(AlarmManager::class.java).cancel(alarmIntent(context))
    }

    private fun slots(p: SharedPreferences): List<Pair<Int, Int>> {
        val flat = p.getString("slots", null)?.split(',')?.mapNotNull { it.toIntOrNull() } ?: return emptyList()
        return flat.chunked(2).filter { it.size == 2 }.map { it[0] to it[1] }
    }

    private fun alarmIntent(context: Context): PendingIntent = PendingIntent.getBroadcast(
        context,
        0,
        Intent(context, SalawatReminderReceiver::class.java).setAction(ACTION_FIRE),
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
    )

    /** The first slot strictly after [now]; mirrors `upcomingReminders` in Dart. */
    private fun nextAfter(slots: List<Pair<Int, Int>>, now: LocalDateTime): LocalDateTime? {
        // Eight days covers today's remaining slots plus one full week.
        for (d in 0L..7L) {
            val day = now.toLocalDate().plusDays(d)
            val times = slots.filter { it.first == day.dayOfWeek.value }.map { it.second }.sorted()
            for (m in times) {
                val at = day.atTime(m / 60, m % 60)
                if (at.isAfter(now)) return at
            }
        }
        return null
    }

    /** Arms the alarm for the next slot, or clears it when nothing is scheduled. */
    fun scheduleNext(context: Context) {
        val alarms = context.getSystemService(AlarmManager::class.java)
        val pending = alarmIntent(context)
        val next = nextAfter(slots(prefs(context)), LocalDateTime.now())
        if (next == null) {
            alarms.cancel(pending)
            return
        }
        val at = next.atZone(ZoneId.systemDefault()).toInstant().toEpochMilli()
        // Inexact like the notification reminders, so no exact-alarm permission is needed.
        alarms.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, pending)
    }

    fun fire(context: Context) {
        val p = prefs(context)
        if (!p.contains("slots")) return
        val power = context.getSystemService(PowerManager::class.java)
        val keyguard = context.getSystemService(KeyguardManager::class.java)
        // An overlay can't show over the lock screen, and nobody sees it with the screen off.
        if (Settings.canDrawOverlays(context) && power.isInteractive && !keyguard.isKeyguardLocked) {
            alert(context, p)
            SalawatOverlayWindow.show(context)
        } else {
            notify(context, p)
        }
    }

    /** The sound and vibration a notification would have made, minus Do Not Disturb and silent mode. */
    private fun alert(context: Context, p: SharedPreferences) {
        val audio = context.getSystemService(AudioManager::class.java)
        val filter = context.getSystemService(NotificationManager::class.java).currentInterruptionFilter
        if (filter != NotificationManager.INTERRUPTION_FILTER_ALL && filter != NotificationManager.INTERRUPTION_FILTER_UNKNOWN) return
        if (p.getBoolean("sound", true) && audio.ringerMode == AudioManager.RINGER_MODE_NORMAL) {
            RingtoneManager.getRingtone(context, RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION))?.apply {
                audioAttributes = AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_NOTIFICATION)
                    .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                    .build()
                play()
            }
        }
        if (p.getBoolean("vibration", true) && audio.ringerMode != AudioManager.RINGER_MODE_SILENT) {
            val vibrator = if (Build.VERSION.SDK_INT >= 31) {
                context.getSystemService(VibratorManager::class.java).defaultVibrator
            } else {
                @Suppress("DEPRECATION")
                context.getSystemService(Vibrator::class.java)
            }
            // Two short pulses.
            val pattern = longArrayOf(0, 80, 120, 80)
            if (Build.VERSION.SDK_INT >= 26) {
                vibrator.vibrate(VibrationEffect.createWaveform(pattern, -1))
            } else {
                @Suppress("DEPRECATION")
                vibrator.vibrate(pattern, -1)
            }
        }
    }

    private fun notify(context: Context, p: SharedPreferences) {
        if (Build.VERSION.SDK_INT >= 33 &&
            context.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED
        ) return
        val manager = context.getSystemService(NotificationManager::class.java)
        if (!manager.areNotificationsEnabled()) return
        val sound = p.getBoolean("sound", true)
        val vibration = p.getBoolean("vibration", true)
        val channelId = p.getString("channelId", null) ?: return

        val builder = if (Build.VERSION.SDK_INT >= 26) {
            // Same id and settings as the channel flutter_local_notifications creates.
            if (manager.getNotificationChannel(channelId) == null) {
                manager.createNotificationChannel(
                    NotificationChannel(channelId, p.getString("channelName", channelId), NotificationManager.IMPORTANCE_HIGH).apply {
                        if (!sound) setSound(null, null)
                        enableVibration(vibration)
                    },
                )
            }
            Notification.Builder(context, channelId)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(context)
                .setPriority(Notification.PRIORITY_HIGH)
                .setDefaults((if (sound) Notification.DEFAULT_SOUND else 0) or (if (vibration) Notification.DEFAULT_VIBRATE else 0))
        }
        val launch = context.packageManager.getLaunchIntentForPackage(context.packageName)
        builder
            .setSmallIcon(R.drawable.ic_notification)
            .setColor(context.getColor(R.color.notification_accent))
            .setContentTitle(p.getString("title", null))
            .setContentText(p.getString("body", null))
            .setCategory(Notification.CATEGORY_REMINDER)
            .setAutoCancel(true)
        if (launch != null) {
            builder.setContentIntent(PendingIntent.getActivity(context, 0, launch, PendingIntent.FLAG_IMMUTABLE))
        }
        manager.notify(NOTIFICATION_ID, builder.build())
    }
}
