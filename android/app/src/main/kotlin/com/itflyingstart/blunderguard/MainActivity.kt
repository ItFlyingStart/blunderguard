package com.itflyingstart.blunderguard

import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.util.concurrent.Executors

/** Receives games that other apps share as text or as a file. */
class MainActivity : FlutterActivity() {
    private val reader = Executors.newSingleThreadExecutor()
    private var channel: MethodChannel? = null
    private var shared: ByteArray? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // A recreated activity still has the intent it was first started with.
        if (savedInstanceState == null) receive(intent)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "blunderguard/share").apply {
            setMethodCallHandler { call, result ->
                if (call.method == "take") {
                    result.success(shared)
                    shared = null
                } else {
                    result.notImplemented()
                }
            }
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        receive(intent)
    }

    override fun onDestroy() {
        reader.shutdown()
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
        reader.execute {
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
    }
}
