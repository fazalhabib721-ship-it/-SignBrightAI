// Creates a CameraX and MediaPipe view for each Flutter scanner instance.

package com.example.signbright_ai_ui

import android.content.Context
import androidx.fragment.app.FragmentActivity
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.StandardMessageCodec
import io.flutter.plugin.platform.PlatformView
import io.flutter.plugin.platform.PlatformViewFactory

class HandCameraFactory(
    private val activity: FragmentActivity,
    private val messenger: BinaryMessenger
) : PlatformViewFactory(StandardMessageCodec.INSTANCE) {

    override fun create(
        context: Context,
        viewId: Int,
        args: Any?
    ): PlatformView {

        val params = args as? Map<*, *>
        val frontCamera = params?.get("frontCamera") as? Boolean ?: false

        return HandTrackingView(
            context,
            activity,
            messenger,
            viewId,
            frontCamera
        )
    }
}