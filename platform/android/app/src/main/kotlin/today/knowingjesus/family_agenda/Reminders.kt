package today.knowingjesus.family_agenda

import android.app.AlarmManager
import android.app.KeyguardManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import org.json.JSONArray
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.Locale

/**
 * Reminders on this phone only. The app hands over a list for a year, by the clock on the wall.
 * Here only the next one is waited for; when it was shown, the one after it. So they never run out after a few weeks.
 */
class Reminders : BroadcastReceiver() {
    override fun onReceive(c: Context, i: Intent) {
        // After the clock was changed, what was shown counts from now.
        if (i.action == Intent.ACTION_TIME_CHANGED || i.action == Intent.ACTION_TIMEZONE_CHANGED) {
            val now = System.currentTimeMillis()
            if (box(c).getLong("shown", 0) > now) box(c).edit().putLong("shown", now).commit()
        }
        go(c)
    }

    companion object {
        private const val SHOW = "today.knowingjesus.family_agenda.REMIND"
        private const val LATE = 2 * 60 * 60 * 1000L
        private fun box(c: Context) = c.getSharedPreferences("reminders", Context.MODE_PRIVATE)
        private fun bell(c: Context) = c.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        fun allowed(c: Context) = Build.VERSION.SDK_INT < 24 || bell(c).areNotificationsEnabled()

        private fun list(c: Context): JSONObject = try {
            JSONObject(box(c).getString("plan", null) ?: older(c))
        } catch (e: Exception) {
            JSONObject()
        }

        /** What version 1.3.0 had planned counts until the app is opened again. */
        private fun older(c: Context): String {
            val l = JSONArray(box(c).getString("list", "[]"))
            val f = SimpleDateFormat("yyyy-MM-dd'T'HH:mm", Locale.US)
            return JSONObject().put("l", JSONArray((0 until l.length()).map { n ->
                val o = l.getJSONObject(n)
                JSONObject().put("on", f.format(o.getLong("at"))).put("id", o.getString("title")).put("title", o.getString("title")).put("text", o.getString("text")).put("short", "").put("group", "")
            })).toString()
        }

        fun keep(c: Context, t: String) {
            // What is due in this very moment is shown from the old list first.
            go(c)
            val e = box(c).edit().putString("plan", t).remove("list")
            if (!box(c).contains("shown")) e.putLong("shown", System.currentTimeMillis())
            e.commit()
            // Lent to a child, or nothing planned any more: nothing old stays to be read.
            if ((JSONObject(t).optJSONArray("l") ?: JSONArray()).length() == 0) bell(c).cancelAll()
            go(c)
        }

        /** Shows what is due, then waits for the next one. Also after the phone was switched off and on. */
        fun go(c: Context) {
            val j = list(c)
            val l = j.optJSONArray("l") ?: JSONArray()
            val now = System.currentTimeMillis()
            val shown = maxOf(box(c).getLong("shown", now), now - LATE)
            val f = SimpleDateFormat("yyyy-MM-dd'T'HH:mm", Locale.US)
            var next = Long.MAX_VALUE
            for (n in 0 until l.length()) {
                val o = l.getJSONObject(n)
                val at = f.parse(o.getString("on"))?.time ?: continue
                if (at > now) next = minOf(next, at) else if (at > shown) show(c, o, j)
            }
            box(c).edit().putLong("shown", now).commit()
            val a = c.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val p = PendingIntent.getBroadcast(c, 0, Intent(c, Reminders::class.java).setAction(SHOW), PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
            if (next == Long.MAX_VALUE) return a.cancel(p)
            // To the minute where Android allows it: school does not wait.
            if (Build.VERSION.SDK_INT < 31 || a.canScheduleExactAlarms()) a.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, next, p)
            else a.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, next, p)
        }

        private fun show(c: Context, o: JSONObject, j: JSONObject) {
            val m = bell(c)
            if (Build.VERSION.SDK_INT >= 26) m.createNotificationChannel(NotificationChannel("reminders", j.optString("group", "Reminders"), NotificationManager.IMPORTANCE_HIGH))
            val open = PendingIntent.getActivity(c, 3, Intent(c, MainActivity::class.java).setFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_NEW_TASK), PendingIntent.FLAG_IMMUTABLE)
            @Suppress("DEPRECATION")
            fun build(title: String, text: String) = (if (Build.VERSION.SDK_INT >= 26) Notification.Builder(c, "reminders") else Notification.Builder(c))
                .setSmallIcon(R.mipmap.ic_mono).setContentTitle(title).setContentText(text).setContentIntent(open).setAutoCancel(true)
            val plain = build("KJT Family Agenda", o.getString("short"))
            val all = j.optBoolean("all")
            // On a locked screen only the time can be read, unless the parent wants more.
            val locked = (c.getSystemService(Context.KEYGUARD_SERVICE) as KeyguardManager).isKeyguardLocked
            val b = if (locked && !all) plain else build(o.getString("title"), o.getString("text")).setPublicVersion(plain.build())
            m.notify((o.getString("id") + o.getString("on")).hashCode(), b.setVisibility(if (all) Notification.VISIBILITY_PUBLIC else Notification.VISIBILITY_PRIVATE).build())
        }
    }
}
