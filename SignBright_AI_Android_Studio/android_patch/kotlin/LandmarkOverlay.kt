// Maps normalized MediaPipe points into the visible preview and draws connections.

package com.example.signbright_ai_ui

import android.content.Context
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.view.View
import kotlin.math.min

class LandmarkOverlay(context: Context) : View(context) {
    private var hands = emptyList<List<List<Double>>>()
    private var imageWidth = 1
    private var imageHeight = 1
    private val line = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = Color.WHITE
        strokeWidth = resources.displayMetrics.density * 1.4f
    }
    private val point = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = Color.rgb(172, 241, 217)
    }
    private val links = listOf(
        0 to 1, 1 to 2, 2 to 3, 3 to 4, 0 to 5, 5 to 6, 6 to 7, 7 to 8,
        5 to 9, 9 to 10, 10 to 11, 11 to 12, 9 to 13, 13 to 14,
        14 to 15, 15 to 16, 13 to 17, 17 to 18, 18 to 19, 19 to 20, 17 to 0
    )

    fun show(hands: List<List<List<Double>>>, inputWidth: Int, inputHeight: Int) {
        this.hands = hands
        imageWidth = inputWidth
        imageHeight = inputHeight
        invalidate()
    }

    override fun onDraw(canvas: Canvas) {
        super.onDraw(canvas)
        val scale = min(width.toFloat() / imageWidth, height.toFloat() / imageHeight)
        val w = imageWidth * scale
        val h = imageHeight * scale
        val left = (width - w) / 2
        val top = (height - h) / 2
        for (hand in hands) {
            if (hand.size != 21) continue
            fun x(i: Int) = left + hand[i][0].toFloat() * w
            fun y(i: Int) = top + hand[i][1].toFloat() * h
            for ((a, b) in links) canvas.drawLine(x(a), y(a), x(b), y(b), line)
            for (i in hand.indices) canvas.drawCircle(x(i), y(i), 2.5f * resources.displayMetrics.density, point)
        }
    }
}
