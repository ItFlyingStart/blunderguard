package com.itflyingstart.blunderguard

import android.content.ActivityNotFoundException
import android.content.Intent
import android.media.AudioManager
import android.net.Uri
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.util.concurrent.Executors

/** Receives games from other apps, and saves files where the user wants them. */
class MainActivity : FlutterActivity() {
    private val worker = Executors.newSingleThreadExecutor()
    private var channel: MethodChannel? = null
    private var shared: ByteArray? = null
    private var saving: Pair<ByteArray, MethodChannel.Result>? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // A recreated activity still has the intent it was first started with.
        if (savedInstanceState == null) receive(intent)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "blunderguard/audio").setMethodCallHandler { call, result ->
            when (call.method) {
                "othersPlay" -> result.success((getSystemService(AUDIO_SERVICE) as AudioManager).isMusicActive)
                else -> result.notImplemented()
            }
        }
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "blunderguard/share").apply {
            setMethodCallHandler { call, result ->
                when (call.method) {
                    "take" -> {
                        result.success(shared)
                        shared = null
                    }
                    "save" -> save(call.argument("name")!!, call.argument("bytes")!!, result)
                    else -> result.notImplemented()
                }
            }
        }
    }

    private fun save(name: String, bytes: ByteArray, result: MethodChannel.Result) {
        if (saving != null) return result.error("busy", null, null)
        val intent = Intent(Intent.ACTION_CREATE_DOCUMENT)
            .addCategory(Intent.CATEGORY_OPENABLE)
            .setType("application/json")
            .putExtra(Intent.EXTRA_TITLE, name)
        saving = bytes to result
        try {
            @Suppress("DEPRECATION")
            startActivityForResult(intent, SAVE_REQUEST)
        } catch (e: ActivityNotFoundException) {
            saving = null
            result.error("unavailable", e.message, null)
        }
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        @Suppress("DEPRECATION")
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != SAVE_REQUEST) return
        val (bytes, result) = saving ?: return
        saving = null
        val uri = data?.data
        if (resultCode != RESULT_OK || uri == null) return result.success(false)
        worker.execute {
            val error = try {
                // "wt" also shortens a longer file that is being replaced.
                contentResolver.openOutputStream(uri, "wt")!!.use { it.write(bytes) }
                null
            } catch (e: Exception) {
                e
            }
            runOnUiThread {
                if (error == null) result.success(true) else result.error("failed", error.message, null)
            }
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        receive(intent)
    }

    override fun onDestroy() {
        worker.shutdown()
        super.onDestroy()
    }

    private fun receive(intent: Intent) {
        // Reopened from the recent apps list: this was handled before.
        if (intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0) return
        val uri = when (intent.action) {
            Intent.ACTION_VIEW -> intent.data
            Intent.ACTION_SEND -> {
                intent.getStringExtra(Intent.EXTRA_TEXT)?.let { return deliver(it.toByteArray()) }
                if (Build.VERSION.SDK_INT >= 33) {
                    intent.getParcelableExtra(Intent.EXTRA_STREAM, Uri::class.java)
                } else {
                    @Suppress("DEPRECATION")
                    intent.getParcelableExtra<Uri>(Intent.EXTRA_STREAM)
                }
            }
            else -> null
        } ?: return
        // Other schemes could make the app open its own private files.
        if (uri.scheme != "content") return
        worker.execute {
            val bytes = try {
                read(uri)
            } catch (_: Exception) {
                ByteArray(0)
            }
            runOnUiThread { deliver(bytes) }
        }
    }

    /** Reads just past the limit, so that the app can tell a file is too large. */
    private fun read(uri: Uri): ByteArray {
        val output = ByteArrayOutputStream()
        contentResolver.openInputStream(uri)?.use { input ->
            val buffer = ByteArray(8192)
            while (output.size() <= MAX_BYTES) {
                val count = input.read(buffer)
                if (count < 0) break
                output.write(buffer, 0, count)
            }
        }
        return output.toByteArray()
    }

    private fun deliver(bytes: ByteArray) {
        shared = bytes
        channel?.invokeMethod("shared", null)
    }

    private companion object {
        const val MAX_BYTES = 2 * 1024 * 1024
        const val SAVE_REQUEST = 4711
    }
}
