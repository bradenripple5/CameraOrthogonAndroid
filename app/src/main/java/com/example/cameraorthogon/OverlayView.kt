package com.example.cameraorthogon

import android.content.Context
import android.graphics.*
import android.util.AttributeSet
import android.view.View
import kotlin.math.min

class OverlayView @JvmOverloads constructor(
    context: Context,
    attrs: AttributeSet? = null
) : View(context, attrs) {
    
    var shapes: List<OrthogonShape> = emptyList()
    var currentShapeIndex = 0
    var opacity = 0.9f
    var scale = 1.0f
    var rotation = 0
    var showOverlay = true
    var customOverlay: Bitmap? = null
    
    private val outlinePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        style = Paint.Style.STROKE
        strokeWidth = 4f
        color = Color.WHITE
    }
    
    private val auxPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        style = Paint.Style.STROKE
        strokeWidth = 2f
        color = Color.CYAN
    }
    
    private val bisPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        style = Paint.Style.STROKE
        strokeWidth = 3f
        color = Color.GREEN
    }
    
    fun rotate90() {
        rotation = (rotation + 90) % 360
    }
    
    override fun onDraw(canvas: Canvas) {
        super.onDraw(canvas)
        if (!showOverlay) return
        
        canvas.save()
        canvas.translate(width / 2f, height / 2f)
        canvas.rotate(rotation.toFloat())
        
        customOverlay?.let { drawCustom(canvas, it) } ?: drawShape(canvas)
        
        canvas.restore()
    }
    
    private fun drawCustom(canvas: Canvas, img: Bitmap) {
        val imgW = img.width.toFloat()
        val imgH = img.height.toFloat()
        val sx = (width * 0.9f * scale) / imgW
        val sy = (height * 0.9f * scale) / imgH
        val s = min(sx, sy)
        
        val dw = (imgW * s).toInt()
        val dh = (imgH * s).toInt()
        
        val paint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            alpha = (opacity * 255).toInt()
        }
        
        canvas.drawBitmap(img, null, Rect(-dw / 2, -dh / 2, dw / 2, dh / 2), paint)
    }
    
    private fun drawShape(canvas: Canvas) {
        if (shapes.isEmpty() || currentShapeIndex >= shapes.size) return
        
        val shape = shapes[currentShapeIndex]
        if (shape.id == "none") return
        
        val base = min(width, height) * 0.45f * scale
        val w = base + base * shape.ratio.toFloat()
        val h = base
        
        outlinePaint.alpha = (opacity * 255).toInt()
        auxPaint.alpha = (opacity * 230).toInt()
        bisPaint.alpha = (opacity * 255).toInt()
        
        canvas.drawRect(-w / 2, -h / 2, w / 2, h / 2, outlinePaint)
        canvas.drawRect(-w / 2, -h / 2, -w / 2 + base, -h / 2 + base, outlinePaint)
        
        if (shape.ratio > 0.0001) {
            val rectPaint = Paint(outlinePaint).apply {
                alpha = (opacity * 230).toInt()
            }
            canvas.drawRect(-w / 2 + base, -h / 2, w / 2, h / 2, rectPaint)
        }
        
        canvas.drawLine(-w / 2, -h / 2, -w / 2 + base, -h / 2 + base, auxPaint)
        
        if (shape.id == "auron") {
            canvas.drawLine(-w / 2 + base / 2, -h / 2, -w / 2 + base / 2, -h / 2 + base, bisPaint)
        }
    }
    
    fun createOverlayBitmap(w: Int, h: Int): Bitmap {
        val bmp = Bitmap.createBitmap(w, h, Bitmap.Config.ARGB_8888)
        val c = Canvas(bmp)
        
        c.save()
        c.translate(w / 2f, h / 2f)
        c.rotate(rotation.toFloat())
        
        customOverlay?.let { drawCustom(c, it) } ?: drawShape(c)
        
        c.restore()
        return bmp
    }
}
