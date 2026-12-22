// Registers the camera platform view and handles permission and speech requests.

package com.example.signbright_ai_ui

import android.Manifest
import android.content.pm.PackageManager
import android.speech.tts.TextToSpeech
import androidx.activity.result.contract.ActivityResultContracts
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.Locale

class MainActivity : FlutterFragmentActivity() {
    private var permissionReply: MethodChannel.Result? = null
    private val permission = registerForActivityResult(
        ActivityResultContracts.RequestPermission()
    ) { granted ->
        permissionReply?.success(granted)
        permissionReply = null
    }
    private var speech: TextToSpeech? = null
    private var speechReady = false

    override fun configureFlutterEngine(engine: FlutterEngine) {
        super.configureFlutterEngine(engine)
        val messenger = engine.dartExecutor.binaryMessenger
        engine.platformViewsController.registry.registerViewFactory(
            "signbright/camera", HandCameraFactory(this, messenger)
        )
        speech = TextToSpeech(this) { speechReady = it == TextToSpeech.SUCCESS }
        MethodChannel(messenger, "signbright/device").setMethodCallHandler { call, reply ->
            when (call.method) {
                "requestCamera" -> when {
                    ContextCompat.checkSelfPermission(this, Manifest.permission.CAMERA) ==
                        PackageManager.PERMISSION_GRANTED -> reply.success(true)
                    permissionReply != null -> reply.error("BUSY", "Permission request in progress", null)
                    else -> {
                        permissionReply = reply
                        permission.launch(Manifest.permission.CAMERA)
                    }
                }
                "speak" -> {
                    val word = call.argument<String>("word").orEmpty()
                    val language = call.argument<String>("language") ?: "en"
                    val tts = speech
                    if (!speechReady || tts == null) {
                        reply.success(false)
                    } else {
                        val locale = Locale.forLanguageTag(language)
                        val available = tts.setLanguage(locale) >= TextToSpeech.LANG_AVAILABLE
                        reply.success(available && tts.speak(
                            word, TextToSpeech.QUEUE_FLUSH, null, "signbright-word"
                        ) == TextToSpeech.SUCCESS)
                    }
                }
                else -> reply.notImplemented()
            }
        }
    }

    override fun onDestroy() {
        speechReady = false
        speech?.shutdown()
        speech = null
        super.onDestroy()
    }
}
