
// Binds camera use cases, analyzes frames off the UI thread and publishes points.

package com.example.signbright_ai_ui

import android.content.Context
import android.graphics.Bitmap
import android.graphics.Matrix
import android.view.View
import android.widget.FrameLayout
import androidx.camera.core.CameraSelector
import androidx.camera.core.ImageAnalysis
import androidx.camera.core.ImageProxy
import androidx.camera.core.Preview
import androidx.camera.core.UseCase
import androidx.camera.lifecycle.ProcessCameraProvider
import androidx.camera.view.PreviewView
import androidx.core.content.ContextCompat
import androidx.fragment.app.FragmentActivity
import com.google.mediapipe.framework.image.BitmapImageBuilder
import com.google.mediapipe.tasks.core.BaseOptions
import com.google.mediapipe.tasks.vision.core.RunningMode
import com.google.mediapipe.tasks.vision.handlandmarker.HandLandmarker
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.platform.PlatformView
import java.util.concurrent.Executors

class HandTrackingView(
    context: Context,
    private val activity: FragmentActivity,
    messenger: BinaryMessenger,
    viewId: Int,
    private val frontCamera: Boolean = false
) : PlatformView, EventChannel.StreamHandler {

    private val root = FrameLayout(context)

    private val previewView = PreviewView(context).apply {
        implementationMode = PreviewView.ImplementationMode.COMPATIBLE
        scaleType = PreviewView.ScaleType.FIT_CENTER
    }

    private val overlay = LandmarkOverlay(context)
    private val channel = EventChannel(messenger, "signbright/landmarks/$viewId")
    private val worker = Executors.newSingleThreadExecutor()

    private var detector: HandLandmarker? = null
    private var lastTimestamp = -1L
    private var failed = false
    private var provider: ProcessCameraProvider? = null
    private var preview: Preview? = null
    private var analysis: ImageAnalysis? = null
    private var listener: EventChannel.EventSink? = null
    private var failure: String? = null
    private var disposed = false

    init {
        root.addView(previewView, FrameLayout.LayoutParams(-1, -1))
        root.addView(overlay, FrameLayout.LayoutParams(-1, -1))

        channel.setStreamHandler(this)

        val future = ProcessCameraProvider.getInstance(activity)

        future.addListener({
            if (disposed) return@addListener

            try {
                val camera = future.get()
                provider = camera

                val selector = if (frontCamera) {
                    CameraSelector.DEFAULT_FRONT_CAMERA
                } else {
                    CameraSelector.DEFAULT_BACK_CAMERA
                }

                if (!camera.hasCamera(selector)) {
                    publishError("Selected camera is not available")
                    return@addListener
                }

                val cameraPreview = Preview.Builder().build()

                cameraPreview.setSurfaceProvider(
                    previewView.surfaceProvider
                )

                val cameraAnalysis = ImageAnalysis.Builder()
                    .setBackpressureStrategy(
                        ImageAnalysis.STRATEGY_KEEP_ONLY_LATEST
                    )
                    .build()

                preview = cameraPreview
                analysis = cameraAnalysis

                cameraAnalysis.setAnalyzer(worker, ::analyze)

                camera.bindToLifecycle(
                    activity,
                    selector,
                    cameraPreview,
                    cameraAnalysis
                )

            } catch (e: Exception) {
                publishError(e.message ?: "Could not open camera")
            }

        }, ContextCompat.getMainExecutor(activity))
    }

    private fun analyze(frame: ImageProxy) {
        try {
            if (failed) return

            val task = detector ?: HandLandmarker.createFromOptions(
                activity,
                HandLandmarker.HandLandmarkerOptions.builder()
                    .setBaseOptions(
                        BaseOptions.builder()
                            .setModelAssetPath("hand_landmarker.task")
                            .build()
                    )
                    .setRunningMode(RunningMode.VIDEO)
                    .setNumHands(2)
                    .build()
            ).also {
                detector = it
            }

            val raw = frame.toBitmap()
            val angle = frame.imageInfo.rotationDegrees

            val upright = if (angle == 0) raw else Bitmap.createBitmap(
                raw,
                0,
                0,
                raw.width,
                raw.height,
                Matrix().apply {
                    postRotate(angle.toFloat())
                },
                true
            )

            val bitmap = if (upright.config == Bitmap.Config.ARGB_8888) {
                upright
            } else {
                requireNotNull(
                    upright.copy(Bitmap.Config.ARGB_8888, false)
                )
            }

            val width = bitmap.width
            val height = bitmap.height

            val timestamp = maxOf(
                lastTimestamp + 1,
                frame.imageInfo.timestamp / 1_000_000
            )

            lastTimestamp = timestamp

            val image = BitmapImageBuilder(bitmap).build()

            val detection = try {
                task.detectForVideo(image, timestamp)
            } finally {
                image.close()

                if (bitmap !== upright) bitmap.recycle()
                if (upright !== raw) upright.recycle()

                raw.recycle()
            }

            val hands = detection.landmarks().map { hand ->
                hand.map { point ->
                    listOf(
                        point.x().toDouble(),
                        point.y().toDouble(),
                        point.z().toDouble()
                    )
                }
            }

            val slots = MutableList(2) {
                List(21) {
                    listOf(0.0, 0.0, 0.0)
                }
            }

            hands.forEachIndexed { i, hand ->
                val side = detection.handedness()[i][0].categoryName()

                slots[if (side == "Left") 0 else 1] = hand
            }

            val displayHands = if (frontCamera) {
                hands.map { hand ->
                    hand.map { point ->
                        listOf(
                            1.0 - point[0],
                            point[1],
                            point[2]
                        )
                    }
                }
            } else {
                hands
            }

            activity.runOnUiThread {
                if (!disposed) {
                    overlay.show(displayHands, width, height)
                    listener?.success(slots)
                }
            }

        } catch (e: Exception) {
            failed = true

            activity.runOnUiThread {
                if (!disposed) {
                    publishError(e.message ?: "Tracking failed")
                }
            }

        } finally {
            frame.close()
        }
    }

    private fun publishError(message: String) {
        failure = message
        listener?.error("CAMERA", message, null)
    }

    override fun getView(): View = root

    override fun onListen(
        arguments: Any?,
        events: EventChannel.EventSink?
    ) {
        listener = events
        failure?.let {
            events?.error("CAMERA", it, null)
        }
    }

    override fun onCancel(arguments: Any?) {
        listener = null
    }

    override fun dispose() {
        disposed = true

        channel.setStreamHandler(null)
        listener = null

        analysis?.clearAnalyzer()

        val useCases = listOfNotNull<UseCase>(
            preview,
            analysis
        ).toTypedArray()

        if (useCases.isNotEmpty()) {
            provider?.unbind(*useCases)
        }

        worker.execute {
            detector?.close()
        }

        worker.shutdown()
    }
}
