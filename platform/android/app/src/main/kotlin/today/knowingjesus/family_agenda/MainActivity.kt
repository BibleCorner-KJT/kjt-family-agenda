package today.knowingjesus.family_agenda

import android.app.Activity
import android.app.PendingIntent
import android.content.Intent
import android.content.pm.PackageInstaller
import android.content.pm.PackageManager
import android.net.ConnectivityManager
import android.os.Build
import android.os.Bundle
import android.os.CancellationSignal
import android.os.ParcelFileDescriptor
import android.print.PageRange
import android.print.PrintAttributes
import android.print.PrintDocumentAdapter
import android.print.PrintDocumentInfo
import android.print.PrintManager
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream

class MainActivity : FlutterActivity() {
    private var saving: MethodChannel.Result? = null
    private var bytes: ByteArray? = null
    private var asking: MethodChannel.Result? = null

    override fun onCreate(saved: Bundle?) {
        News.stop()
        super.onCreate(saved)
    }

    override fun cleanUpFlutterEngine(engine: FlutterEngine) {
        line = null
        super.cleanUpFlutterEngine(engine)
    }

    override fun configureFlutterEngine(engine: FlutterEngine) {
        super.configureFlutterEngine(engine)
        line = MethodChannel(engine.dartExecutor.binaryMessenger, "today.knowingjesus/agenda")
        line!!.setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "print" -> {
                        print(File(call.argument<String>("path")!!), call.argument<String>("name")!!, call.argument<Boolean>("letter") == true)
                        result.success(null)
                    }
                    "save" -> {
                        saving?.success(false)
                        saving = result
                        bytes = call.argument<ByteArray>("bytes")
                        @Suppress("DEPRECATION")
                        startActivityForResult(
                            Intent(Intent.ACTION_CREATE_DOCUMENT).addCategory(Intent.CATEGORY_OPENABLE)
                                .setType(call.argument<String>("mime")).putExtra(Intent.EXTRA_TITLE, call.argument<String>("name")), SAVE
                        )
                    }
                    "quiet" -> result.success(quiet())
                    // Lent to a child: nothing of the app is to be seen in the list of open apps.
                    "hide" -> {
                        if (call.arguments == true) window.addFlags(WindowManager.LayoutParams.FLAG_SECURE) else window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                        result.success(null)
                    }
                    "metered" -> result.success((getSystemService(CONNECTIVITY_SERVICE) as ConnectivityManager).isActiveNetworkMetered)
                    "go" -> {
                        // Only the telephone and the maps of this phone; the person taps again there.
                        val u = android.net.Uri.parse(call.arguments as String)
                        val act = when (u.scheme) { "tel" -> android.content.Intent.ACTION_DIAL; "geo" -> android.content.Intent.ACTION_VIEW; else -> null }
                        result.success(act != null && try { startActivity(android.content.Intent(act, u)); true } catch (e: Exception) { false })
                    }
                    "mayRemind" -> {
                        val ok = Build.VERSION.SDK_INT < 33 || checkSelfPermission(android.Manifest.permission.POST_NOTIFICATIONS) == PackageManager.PERMISSION_GRANTED
                        if (ok) result.success(Reminders.allowed(this)) else {
                            // The answer comes when the person has answered.
                            asking?.success(false)
                            asking = result
                            requestPermissions(arrayOf(android.Manifest.permission.POST_NOTIFICATIONS), ASK)
                        }
                    }
                    "reminds" -> result.success(Reminders.allowed(this))
                    "remindSettings" -> {
                        startActivity(
                            if (Build.VERSION.SDK_INT >= 26) Intent(android.provider.Settings.ACTION_APP_NOTIFICATION_SETTINGS).putExtra(android.provider.Settings.EXTRA_APP_PACKAGE, packageName)
                            else Intent(android.provider.Settings.ACTION_APPLICATION_DETAILS_SETTINGS, android.net.Uri.parse("package:$packageName"))
                        )
                        result.success(true)
                    }
                    "watch" -> {
                        News.watch(this, call.arguments == true)
                        result.success(null)
                    }
                    "install" -> {
                        install(File(call.arguments as String))
                        result.success(null)
                    }
                    else -> if (!News.shared(this, call, result)) result.notImplemented()
                }
            } catch (e: Exception) {
                if (call.method == "save") saving = null
                result.error("failed", e.javaClass.simpleName, null)
            }
        }
    }

    private fun print(f: File, name: String, letter: Boolean) {
        val a = object : PrintDocumentAdapter() {
            override fun onLayout(old: PrintAttributes?, new: PrintAttributes?, c: CancellationSignal?, r: LayoutResultCallback, x: Bundle?) {
                if (c?.isCanceled == true) return r.onLayoutCancelled()
                r.onLayoutFinished(PrintDocumentInfo.Builder("$name.pdf").setContentType(PrintDocumentInfo.CONTENT_TYPE_DOCUMENT).build(), true)
            }

            override fun onWrite(p: Array<out PageRange>?, to: ParcelFileDescriptor, c: CancellationSignal?, r: WriteResultCallback) {
                try {
                    FileOutputStream(to.fileDescriptor).use { o -> f.inputStream().use { it.copyTo(o) } }
                    r.onWriteFinished(arrayOf(PageRange.ALL_PAGES))
                } catch (e: Exception) {
                    r.onWriteFailed(null)
                }
            }

            override fun onFinish() {
                f.delete()
            }
        }
        (getSystemService(PRINT_SERVICE) as PrintManager).print(
            name, a, PrintAttributes.Builder().setMediaSize(if (letter) PrintAttributes.MediaSize.NA_LETTER else PrintAttributes.MediaSize.ISO_A4).setColorMode(PrintAttributes.COLOR_MODE_MONOCHROME).build()
        )
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(code: Int, status: Int, data: Intent?) {
        if (code == SAVE) {
            val r = saving ?: return
            val b = bytes
            saving = null
            bytes = null
            val u = data?.data
            val ok = status == Activity.RESULT_OK && u != null && b != null && try {
                contentResolver.openOutputStream(u, "wt")!!.use { it.write(b) }
                true
            } catch (e: Exception) {
                false
            }
            r.success(ok)
            return
        }
        @Suppress("DEPRECATION")
        super.onActivityResult(code, status, data)
    }

    /** Android lets an app update itself without a question when it did the last installation itself. */
    private fun quiet(): Boolean = Build.VERSION.SDK_INT >= 31 && packageManager.canRequestPackageInstalls() &&
        packageManager.getInstallSourceInfo(packageName).installingPackageName == packageName

    /** Hands the new version to Android, which refuses anything without the same key. */
    private fun install(apk: File) {
        val pi = packageManager.packageInstaller
        val p = PackageInstaller.SessionParams(PackageInstaller.SessionParams.MODE_FULL_INSTALL)
        p.setAppPackageName(packageName)
        if (Build.VERSION.SDK_INT >= 31) p.setRequireUserAction(PackageInstaller.SessionParams.USER_ACTION_NOT_REQUIRED)
        pi.openSession(pi.createSession(p)).use { s ->
            s.openWrite("app", 0, apk.length()).use { out ->
                apk.inputStream().use { it.copyTo(out) }
                s.fsync(out)
            }
            val back = PendingIntent.getActivity(
                this, 2, Intent(this, MainActivity::class.java).setAction(INSTALL).setFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP),
                PendingIntent.FLAG_UPDATE_CURRENT or (if (Build.VERSION.SDK_INT >= 31) PendingIntent.FLAG_MUTABLE else 0)
            )
            s.commit(back.intentSender)
        }
    }

    override fun onRequestPermissionsResult(code: Int, names: Array<out String>, answers: IntArray) {
        if (code == ASK) {
            asking?.success(Reminders.allowed(this))
            asking = null
            return
        }
        super.onRequestPermissionsResult(code, names, answers)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        if (intent.action != INSTALL) return
        if (intent.getIntExtra(PackageInstaller.EXTRA_STATUS, PackageInstaller.STATUS_FAILURE) == PackageInstaller.STATUS_PENDING_USER_ACTION) {
            @Suppress("DEPRECATION")
            intent.getParcelableExtra<Intent>(Intent.EXTRA_INTENT)?.let { startActivity(it) }
        }
    }

    companion object {
        /** The way to the open app. */
        var line: MethodChannel? = null
        private const val SAVE = 7
        private const val ASK = 8
        private const val INSTALL = "today.knowingjesus.family_agenda.INSTALL"
    }
}
