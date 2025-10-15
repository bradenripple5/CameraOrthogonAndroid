package com.example.cameraorthogon

import android.Manifest
import android.content.ContentValues
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.*
import android.net.Uri
import android.os.Bundle
import android.provider.MediaStore
import android.util.Size
import android.view.View
import android.widget.*
import androidx.appcompat.app.AppCompatActivity
import androidx.camera.core.*
import androidx.camera.lifecycle.ProcessCameraProvider
import androidx.camera.view.PreviewView
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import java.io.FileOutputStream
import kotlin.math.sqrt

class MainActivity : AppCompatActivity() {
    private lateinit var previewView: PreviewView
    private lateinit var overlayView: OverlayView
    private lateinit var btnCapture: ImageButton
    private lateinit var btnFlip: ImageButton
    private lateinit var btnRotate: ImageButton
    private lateinit var btnSettings: ImageButton
    private lateinit var thumbnail: ImageView
    private lateinit var settingsPanel: LinearLayout
    private lateinit var carouselPanel: LinearLayout
    private lateinit var chkShowOverlay: CheckBox
    private lateinit var chkSaveOverlay: CheckBox
    private lateinit var seekOpacity: SeekBar
    private lateinit var seekSize: SeekBar
    private lateinit var sizeDisplay: TextView
    
    private var imageCapture: ImageCapture? = null
    private var cameraProvider: ProcessCameraProvider? = null
    private var isBackCamera = true
    private var currentShapeIndex = 9
    private var customOverlay: Bitmap? = null
    
    private val orthogonShapes = listOf(
        OrthogonShape("quadrat", "Quadrat", 1.0),
        OrthogonShape("hemidiagon", "Hemidiagon", sqrt(2.0) / 2),
        OrthogonShape("trion", "Trion", 2.0 / 3.0),
        OrthogonShape("quadriagon", "Quadriagon", sqrt(2.0)),
        OrthogonShape("biauron", "Biauron", 2 * PHI - 2),
        OrthogonShape("penton", "Penton", sqrt(5.0) / 2),
        OrthogonShape("diagon", "Diagon", sqrt(2.0) - 1),
        OrthogonShape("bipenton", "Bipenton", sqrt(5.0)),
        OrthogonShape("hemiolion", "Hemiolion", 1.5),
        OrthogonShape("auron", "Auron/Golden", PHI - 1),
        OrthogonShape("sixton", "Sixton", sqrt(3.0)),
        OrthogonShape("doppelquadrat", "Doppelquadrat", 2.0),
        OrthogonShape("none", "None", 0.0)
    )
    
    companion object {
        private const val REQUEST_CAMERA = 1001
        private const val REQUEST_IMAGE = 1002
        private val PHI = (1 + sqrt(5.0)) / 2
    }
    
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_main)
        
        initViews()
        setupListeners()
        buildCarousel()
        
        if (checkPermissions()) startCamera()
        else requestPermissions()
    }
    
    private fun initViews() {
        previewView = findViewById(R.id.previewView)
        overlayView = findViewById(R.id.overlayView)
        btnCapture = findViewById(R.id.btnCapture)
        btnFlip = findViewById(R.id.btnFlip)
        btnRotate = findViewById(R.id.btnRotate)
        btnSettings = findViewById(R.id.btnSettings)
        thumbnail = findViewById(R.id.thumbnail)
        settingsPanel = findViewById(R.id.settingsPanel)
        carouselPanel = findViewById(R.id.carouselPanel)
        chkShowOverlay = findViewById(R.id.chkShowOverlay)
        chkSaveOverlay = findViewById(R.id.chkSaveOverlay)
        seekOpacity = findViewById(R.id.seekOpacity)
        seekSize = findViewById(R.id.seekSize)
        sizeDisplay = findViewById(R.id.sizeDisplay)
        
        overlayView.shapes = orthogonShapes
        overlayView.currentShapeIndex = currentShapeIndex
    }
    
    private fun setupListeners() {
        btnCapture.setOnClickListener { capturePhoto() }
        btnFlip.setOnClickListener { 
            isBackCamera = !isBackCamera
            startCamera() 
        }
        btnRotate.setOnClickListener {
            overlayView.rotate90()
            overlayView.invalidate()
        }
        btnSettings.setOnClickListener {
            val visible = settingsPanel.visibility == View.VISIBLE
            settingsPanel.visibility = if (visible) View.GONE else View.VISIBLE
            carouselPanel.visibility = if (visible) View.VISIBLE else View.GONE
        }
        
        thumbnail.setOnClickListener { pickImage() }
        thumbnail.setOnLongClickListener {
            customOverlay = null
            overlayView.customOverlay = null
            overlayView.invalidate()
            thumbnail.setImageResource(android.R.drawable.ic_menu_camera)
            Toast.makeText(this, "Overlay cleared", Toast.LENGTH_SHORT).show()
            true
        }
        
        chkShowOverlay.setOnCheckedChangeListener { _, checked ->
            overlayView.showOverlay = checked
            overlayView.invalidate()
        }
        
        seekOpacity.setOnSeekBarChangeListener(object : SeekBar.OnSeekBarChangeListener {
            override fun onProgressChanged(sb: SeekBar, progress: Int, fromUser: Boolean) {
                overlayView.opacity = progress / 100f
                overlayView.invalidate()
            }
            override fun onStartTrackingTouch(sb: SeekBar) {}
            override fun onStopTrackingTouch(sb: SeekBar) {}
        })
        
        seekSize.setOnSeekBarChangeListener(object : SeekBar.OnSeekBarChangeListener {
            override fun onProgressChanged(sb: SeekBar, progress: Int, fromUser: Boolean) {
                val scale = 0.1f + (progress / 100f) * 1.9f
                overlayView.scale = scale
                overlayView.invalidate()
                sizeDisplay.text = "${(scale * 100).toInt()}%"
            }
            override fun onStartTrackingTouch(sb: SeekBar) {}
            override fun onStopTrackingTouch(sb: SeekBar) {}
        })
    }
    
    private fun buildCarousel() {
        carouselPanel.removeAllViews()
        
        orthogonShapes.forEachIndexed { index, shape ->
            val itemView = layoutInflater.inflate(R.layout.carousel_item, carouselPanel, false)
            val shapePreview = itemView.findViewById<ImageView>(R.id.shapePreview)
            val shapeLabel = itemView.findViewById<TextView>(R.id.shapeLabel)
            
            shapePreview.setImageBitmap(createShapePreview(shape))
            shapeLabel.text = shape.name
            
            itemView.setOnClickListener {
                currentShapeIndex = index
                overlayView.currentShapeIndex = currentShapeIndex
                overlayView.invalidate()
                updateCarousel()
            }
            
            carouselPanel.addView(itemView)
        }
        updateCarousel()
    }
    
    private fun updateCarousel() {
        for (i in 0 until carouselPanel.childCount) {
            carouselPanel.getChildAt(i).apply {
                alpha = if (i == currentShapeIndex) 1.0f else 0.5f
                scaleX = if (i == currentShapeIndex) 1.0f else 0.8f
                scaleY = if (i == currentShapeIndex) 1.0f else 0.8f
            }
        }
    }
    
    private fun createShapePreview(shape: OrthogonShape): Bitmap {
        val size = 200
        val bitmap = Bitmap.createBitmap(size, size, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        
        val paint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            style = Paint.Style.STROKE
            strokeWidth = 4f
            color = Color.WHITE
        }
        
        val baseSize = size * 0.4f
        val width = baseSize + baseSize * shape.ratio.toFloat()
        val height = baseSize
        val left = (size - width) / 2
        val top = (size - height) / 2
        
        canvas.drawRect(left, top, left + width, top + height, paint)
        canvas.drawRect(left, top, left + baseSize, top + baseSize, paint)
        
        if (shape.ratio > 0.0001) {
            paint.alpha = 230
            canvas.drawRect(left + baseSize, top, left + width, top + height, paint)
        }
        
        paint.apply {
            color = Color.CYAN
            strokeWidth = 2f
        }
        canvas.drawLine(left, top, left + baseSize, top + baseSize, paint)
        
        if (shape.id == "auron") {
            paint.color = Color.GREEN
            canvas.drawLine(left + baseSize / 2, top, left + baseSize / 2, top + baseSize, paint)
        }
        
        return bitmap
    }
    
    private fun pickImage() {
        val intent = Intent(Intent.ACTION_PICK).apply { type = "image/*" }
        startActivityForResult(intent, REQUEST_IMAGE)
    }
    
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        
        if (requestCode == REQUEST_IMAGE && resultCode == RESULT_OK && data != null) {
            try {
                val uri = data.data
                contentResolver.openInputStream(uri!!).use { stream ->
                    customOverlay = android.graphics.BitmapFactory.decodeStream(stream)
                    overlayView.customOverlay = customOverlay
                    overlayView.invalidate()
                    thumbnail.setImageBitmap(customOverlay)
                    Toast.makeText(this, "Overlay loaded! Long press to clear", Toast.LENGTH_SHORT).show()
                }
            } catch (e: Exception) {
                Toast.makeText(this, "Failed to load image", Toast.LENGTH_SHORT).show()
            }
        }
    }
    
    private fun startCamera() {
        val cameraProviderFuture = ProcessCameraProvider.getInstance(this)
        
        cameraProviderFuture.addListener({
            cameraProvider = cameraProviderFuture.get()
            bindCamera()
        }, ContextCompat.getMainExecutor(this))
    }
    
    private fun bindCamera() {
        val preview = Preview.Builder()
            .setTargetResolution(Size(1280, 1920))
            .build()
        
        imageCapture = ImageCapture.Builder()
            .setCaptureMode(ImageCapture.CAPTURE_MODE_MAXIMIZE_QUALITY)
            .setTargetResolution(Size(1280, 1920))
            .build()
        
        val selector = if (isBackCamera) 
            CameraSelector.DEFAULT_BACK_CAMERA 
        else 
            CameraSelector.DEFAULT_FRONT_CAMERA
        
        cameraProvider?.unbindAll()
        cameraProvider?.bindToLifecycle(this, selector, preview, imageCapture)
        preview.setSurfaceProvider(previewView.surfaceProvider)
    }
    
    private fun capturePhoto() {
        val capture = imageCapture ?: return
        
        val ts = System.currentTimeMillis()
        val values = ContentValues().apply {
            put(MediaStore.MediaColumns.DISPLAY_NAME, "photo-$ts.jpg")
            put(MediaStore.MediaColumns.MIME_TYPE, "image/jpeg")
        }
        
        val opts = ImageCapture.OutputFileOptions.Builder(
            contentResolver,
            MediaStore.Images.Media.EXTERNAL_CONTENT_URI,
            values
        ).build()
        
        capture.takePicture(opts, ContextCompat.getMainExecutor(this),
            object : ImageCapture.OnImageSavedCallback {
                override fun onImageSaved(output: ImageCapture.OutputFileResults) {
                    if (chkSaveOverlay.isChecked && chkShowOverlay.isChecked) {
                        output.savedUri?.let { saveOverlayVersion(it, ts) }
                    }
                    Toast.makeText(this@MainActivity, "Photo saved!", Toast.LENGTH_SHORT).show()
                }
                
                override fun onError(e: ImageCaptureException) {
                    Toast.makeText(this@MainActivity, "Capture failed", Toast.LENGTH_SHORT).show()
                }
            })
    }
    
    private fun saveOverlayVersion(uri: Uri, ts: Long) {
        try {
            val orig = contentResolver.openInputStream(uri)?.use { 
                android.graphics.BitmapFactory.decodeStream(it) 
            } ?: return
            
            val overlay = overlayView.createOverlayBitmap(orig.width, orig.height)
            val combined = Bitmap.createBitmap(orig.width, orig.height, Bitmap.Config.ARGB_8888)
            
            Canvas(combined).apply {
                drawBitmap(orig, 0f, 0f, null)
                drawBitmap(overlay, 0f, 0f, null)
            }
            
            val values = ContentValues().apply {
                put(MediaStore.MediaColumns.DISPLAY_NAME, "photo-$ts-overlay.jpg")
                put(MediaStore.MediaColumns.MIME_TYPE, "image/jpeg")
            }
            
            val outUri = contentResolver.insert(MediaStore.Images.Media.EXTERNAL_CONTENT_URI, values)
            outUri?.let {
                (contentResolver.openOutputStream(it) as? FileOutputStream)?.use { fos ->
                    combined.compress(Bitmap.CompressFormat.JPEG, 95, fos)
                }
            }
            
            overlay.recycle()
            combined.recycle()
            orig.recycle()
        } catch (e: Exception) {
            Toast.makeText(this, "Overlay save failed", Toast.LENGTH_SHORT).show()
        }
    }
    
    private fun checkPermissions() = 
        ContextCompat.checkSelfPermission(this, Manifest.permission.CAMERA) == 
        PackageManager.PERMISSION_GRANTED
    
    private fun requestPermissions() {
        ActivityCompat.requestPermissions(this, arrayOf(Manifest.permission.CAMERA), REQUEST_CAMERA)
    }
    
    override fun onRequestPermissionsResult(req: Int, perms: Array<String>, res: IntArray) {
        super.onRequestPermissionsResult(req, perms, res)
        if (req == REQUEST_CAMERA && res.isNotEmpty() && res[0] == PackageManager.PERMISSION_GRANTED) {
            startCamera()
        } else {
            Toast.makeText(this, "Camera permission required", Toast.LENGTH_LONG).show()
            finish()
        }
    }
}

data class OrthogonShape(
    val id: String,
    val name: String,
    val ratio: Double
)
