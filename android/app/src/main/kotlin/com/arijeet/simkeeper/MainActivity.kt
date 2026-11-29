package com.arijeet.simkeeper

import android.content.Intent
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

/**
 * Receives recharge SMS text that the user explicitly hands to SIMKeeper:
 *  - "Share" from the messaging app (ACTION_SEND, text/plain), or
 *  - selecting text and choosing "SIMKeeper" (ACTION_PROCESS_TEXT).
 *
 * No SMS permission is requested or needed; the app never reads the inbox.
 */
class MainActivity : FlutterActivity() {
    private var pendingText: String? = null
    private var events: EventChannel.EventSink? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger

        MethodChannel(messenger, "simkeeper/share").setMethodCallHandler { call, result ->
            when (call.method) {
                // Text that launched the app; returned once, then cleared.
                "takeInitialText" -> {
                    result.success(pendingText)
                    pendingText = null
                }
                else -> result.notImplemented()
            }
        }

        EventChannel(messenger, "simkeeper/share/events").setStreamHandler(
            object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, sink: EventChannel.EventSink?) {
                    events = sink
                }

                override fun onCancel(arguments: Any?) {
                    events = null
                }
            },
        )

        pendingText = extractText(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        val text = extractText(intent) ?: return
        val sink = events
        if (sink != null) sink.success(text) else pendingText = text
    }

    private fun extractText(intent: Intent?): String? {
        if (intent == null) return null
        val text = when (intent.action) {
            Intent.ACTION_SEND ->
                if (intent.type?.startsWith("text/") == true) {
                    intent.getCharSequenceExtra(Intent.EXTRA_TEXT)?.toString()
                } else {
                    null
                }
            Intent.ACTION_PROCESS_TEXT ->
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                    intent.getCharSequenceExtra(Intent.EXTRA_PROCESS_TEXT)?.toString()
                } else {
                    null
                }
            else -> null
        }
        // Cap the size: a recharge SMS is short, and this keeps a huge share
        // from being pushed through the channel.
        return text?.trim()?.takeIf { it.isNotEmpty() }?.take(4000)
    }
}
