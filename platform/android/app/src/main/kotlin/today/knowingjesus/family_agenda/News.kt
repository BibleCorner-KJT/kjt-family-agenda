package today.knowingjesus.family_agenda

import android.app.KeyguardManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.job.JobInfo
import android.app.job.JobParameters
import android.app.job.JobScheduler
import android.app.job.JobService
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Handler
import android.os.Looper
import io.flutter.FlutterInjector
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Looks for news of the family now and then while the app is closed. Android decides when, about every quarter of an hour.
 * No company carries these messages: the phone itself asks the website of the family, and only the phone can read the answer.
 */
class News : JobService() {
    private val hand = Handler(Looper.getMainLooper())
    private var engine: FlutterEngine? = null
    private var job: JobParameters? = null

    override fun onStartJob(p: JobParameters): Boolean {
        job = p
        hand.postDelayed({ end() }, 150_000)
        // The app is open or sleeps behind others: it looks itself, so that two never write the same file.
        MainActivity.line?.let { l ->
            l.invokeMethod("look", null, object : MethodChannel.Result {
                override fun success(r: Any?) = end()
                override fun error(c: String, m: String?, d: Any?) = end()
                override fun notImplemented() = end()
            })
            return true
        }
        return try {
            val loader = FlutterInjector.instance().flutterLoader()
            loader.startInitialization(applicationContext)
            loader.ensureInitializationComplete(applicationContext, null)
            val e = FlutterEngine(applicationContext)
            engine = e
            now = this
            MethodChannel(e.dartExecutor.binaryMessenger, "today.knowingjesus/agenda").setMethodCallHandler { call, result ->
                try {
                    if (call.method == "done") {
                        result.success(null)
                        hand.post { end() }
                    } else if (!shared(this, call, result)) result.notImplemented()
                } catch (x: Exception) {
                    result.error("failed", x.javaClass.simpleName, null)
                }
            }
            e.dartExecutor.executeDartEntrypoint(DartExecutor.DartEntrypoint(loader.findAppBundlePath(), "background"))
            true
        } catch (x: Exception) {
            end()
            true
        }
    }

    override fun onStopJob(p: JobParameters): Boolean {
        job = null
        end()
        return false
    }

    private fun end() {
        hand.removeCallbacksAndMessages(null)
        if (now === this) now = null
        engine?.destroy()
        engine = null
        job?.let { jobFinished(it, false) }
        job = null
    }

    companion object {
        private const val JOB = 31
        private var now: News? = null

        /** The app is opened: it takes over at once. */
        fun stop() {
            now?.end()
        }

        fun watch(c: Context, on: Boolean) {
            val s = c.getSystemService(Context.JOB_SCHEDULER_SERVICE) as JobScheduler
            if (!on) return s.cancel(JOB)
            if (s.allPendingJobs.any { it.id == JOB }) return
            s.schedule(
                JobInfo.Builder(JOB, ComponentName(c, News::class.java)).setRequiredNetworkType(JobInfo.NETWORK_TYPE_ANY)
                    .setPeriodic(15 * 60 * 1000L).setPersisted(true).build()
            )
        }

        /** What the open app and the closed one both need. */
        fun shared(c: Context, call: MethodCall, result: MethodChannel.Result): Boolean {
            when (call.method) {
                "wrap" -> result.success(Chip.wrap(call.arguments as String))
                "unwrap" -> result.success(Chip.unwrap(call.arguments as String))
                "remind" -> {
                    Reminders.keep(c, call.arguments as String)
                    result.success(true)
                }
                "tell" -> {
                    tell(c, call.argument<String>("title")!!, call.argument<String>("text")!!, call.argument<String>("short")!!, call.argument<String>("group")!!, call.argument<Boolean>("all") == true)
                    result.success(null)
                }
                else -> return false
            }
            return true
        }

        private fun tell(c: Context, title: String, text: String, short: String, group: String, all: Boolean) {
            val m = c.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            if (Build.VERSION.SDK_INT >= 26) m.createNotificationChannel(NotificationChannel("news", group, NotificationManager.IMPORTANCE_DEFAULT))
            val open = PendingIntent.getActivity(c, 4, Intent(c, MainActivity::class.java).setFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_NEW_TASK), PendingIntent.FLAG_IMMUTABLE)
            @Suppress("DEPRECATION")
            fun build(t: String, x: String) = (if (Build.VERSION.SDK_INT >= 26) Notification.Builder(c, "news") else Notification.Builder(c))
                .setSmallIcon(R.mipmap.ic_mono).setContentTitle(t).setContentText(x.substringBefore('\n')).setStyle(Notification.BigTextStyle().bigText(x)).setContentIntent(open).setAutoCancel(true)
            val plain = build("KJT Family Agenda", short)
            // On a locked screen nobody reads what it is, unless the parent wants it.
            val locked = (c.getSystemService(Context.KEYGUARD_SERVICE) as KeyguardManager).isKeyguardLocked
            val b = if (locked && !all) plain else build(title, text).setPublicVersion(plain.build())
            m.notify((System.currentTimeMillis() / 1000).toInt(), b.setVisibility(if (all) Notification.VISIBILITY_PUBLIC else Notification.VISIBILITY_PRIVATE).build())
        }
    }
}
