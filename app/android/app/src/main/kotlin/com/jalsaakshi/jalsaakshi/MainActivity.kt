package com.jalsaakshi.jalsaakshi

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.speech.RecognizerIntent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var pendingSpeech: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "jalsaakshi/speech")
            .setMethodCallHandler { call, result ->
                if (call.method != "recognize") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                if (pendingSpeech != null) {
                    result.error("busy", "A voice note is already in progress.", null)
                    return@setMethodCallHandler
                }
                val intent = Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH).apply {
                    putExtra(RecognizerIntent.EXTRA_LANGUAGE_MODEL, RecognizerIntent.LANGUAGE_MODEL_FREE_FORM)
                    putExtra(RecognizerIntent.EXTRA_LANGUAGE, call.argument<String>("language") ?: "en-IN")
                    putExtra(RecognizerIntent.EXTRA_MAX_RESULTS, 1)
                    putExtra(RecognizerIntent.EXTRA_PROMPT, "Say the source and bottle number")
                }
                pendingSpeech = result
                try {
                    startActivityForResult(intent, SPEECH_REQUEST)
                } catch (_: ActivityNotFoundException) {
                    pendingSpeech = null
                    result.error("unavailable", "This device has no Android speech input service. Type the note instead.", null)
                } catch (_: SecurityException) {
                    pendingSpeech = null
                    result.error("denied", "Android blocked voice input. Check your speech service settings or type the note.", null)
                }
            }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != SPEECH_REQUEST) return
        val result = pendingSpeech ?: return
        pendingSpeech = null
        val text = data?.getStringArrayListExtra(RecognizerIntent.EXTRA_RESULTS)?.firstOrNull()?.trim()
        when {
            resultCode == Activity.RESULT_CANCELED -> result.success(null)
            resultCode == Activity.RESULT_OK && !text.isNullOrEmpty() -> result.success(text)
            else -> result.error("no_result", "No transcript returned. Try again or type the field note.", null)
        }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        pendingSpeech?.success(null)
        pendingSpeech = null
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "jalsaakshi/speech")
            .setMethodCallHandler(null)
        super.cleanUpFlutterEngine(flutterEngine)
    }

    private companion object {
        const val SPEECH_REQUEST = 7815
    }
}
