#!/bin/bash

# Camera Orthogon Android Setup Script
# Run this from your project root directory

PROJECT_ROOT="."
PACKAGE_PATH="app/src/main/java/com/example/cameraorthogon"
RES_PATH="app/src/main/res"
MANIFEST_PATH="app/src/main/AndroidManifest.xml"

echo "🚀 Setting up Camera Orthogon Android project..."

# 1. Delete Compose theme files (not needed)
echo "🗑️  Removing Compose theme files..."
rm -rf "$PACKAGE_PATH/ui"
echo "✅ Compose files removed"

# 2. Create layout directory if it doesn't exist
echo "📁 Creating layout directory..."
mkdir -p "$RES_PATH/layout"

# 3. Create activity_main.xml
echo "📄 Creating activity_main.xml..."
cat > "$RES_PATH/layout/activity_main.xml" << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<FrameLayout xmlns:android="http://schemas.android.com/apk/res/android"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    android:background="#000000">

    <androidx.camera.view.PreviewView
        android:id="@+id/previewView"
        android:layout_width="match_parent"
        android:layout_height="match_parent" />

    <com.example.cameraorthogon.OverlayView
        android:id="@+id/overlayView"
        android:layout_width="match_parent"
        android:layout_height="match_parent" />

    <ImageButton
        android:id="@+id/btnSettings"
        android:layout_width="48dp"
        android:layout_height="48dp"
        android:layout_gravity="top|end"
        android:layout_margin="16dp"
        android:background="@android:drawable/btn_default"
        android:src="@android:drawable/ic_menu_manage"
        android:contentDescription="Settings" />

    <LinearLayout
        android:id="@+id/settingsPanel"
        android:layout_width="match_parent"
        android:layout_height="wrap_content"
        android:layout_gravity="bottom"
        android:layout_marginBottom="120dp"
        android:orientation="vertical"
        android:padding="16dp"
        android:background="#AA000000"
        android:visibility="gone">

        <CheckBox
            android:id="@+id/chkShowOverlay"
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:text="Show overlay"
            android:textColor="#FFFFFF"
            android:checked="true" />

        <CheckBox
            android:id="@+id/chkSaveOverlay"
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:text="Save with overlay"
            android:textColor="#FFFFFF"
            android:checked="true" />

        <TextView
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:text="Opacity"
            android:textColor="#FFFFFF"
            android:layout_marginTop="8dp" />

        <SeekBar
            android:id="@+id/seekOpacity"
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:max="100"
            android:progress="90" />

        <LinearLayout
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:orientation="horizontal"
            android:layout_marginTop="8dp">

            <TextView
                android:layout_width="wrap_content"
                android:layout_height="wrap_content"
                android:text="Size: "
                android:textColor="#FFFFFF" />

            <TextView
                android:id="@+id/sizeDisplay"
                android:layout_width="wrap_content"
                android:layout_height="wrap_content"
                android:text="100%"
                android:textColor="#FFFFFF" />
        </LinearLayout>

        <SeekBar
            android:id="@+id/seekSize"
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:max="100"
            android:progress="50" />
    </LinearLayout>

    <HorizontalScrollView
        android:layout_width="match_parent"
        android:layout_height="100dp"
        android:layout_gravity="bottom"
        android:layout_marginBottom="150dp"
        android:background="#44000000">

        <LinearLayout
            android:id="@+id/carouselPanel"
            android:layout_width="wrap_content"
            android:layout_height="match_parent"
            android:orientation="horizontal"
            android:padding="8dp" />
    </HorizontalScrollView>

    <LinearLayout
        android:layout_width="match_parent"
        android:layout_height="wrap_content"
        android:layout_gravity="bottom"
        android:orientation="horizontal"
        android:gravity="center"
        android:padding="24dp">

        <ImageView
            android:id="@+id/thumbnail"
            android:layout_width="56dp"
            android:layout_height="56dp"
            android:layout_marginEnd="32dp"
            android:src="@android:drawable/ic_menu_camera"
            android:scaleType="centerCrop"
            android:background="@android:drawable/btn_default"
            android:contentDescription="Gallery" />

        <ImageButton
            android:id="@+id/btnCapture"
            android:layout_width="72dp"
            android:layout_height="72dp"
            android:background="@android:drawable/btn_default"
            android:src="@android:drawable/ic_menu_camera"
            android:contentDescription="Capture" />

        <ImageButton
            android:id="@+id/btnFlip"
            android:layout_width="48dp"
            android:layout_height="48dp"
            android:layout_marginStart="16dp"
            android:background="@android:drawable/btn_default"
            android:src="@android:drawable/ic_menu_revert"
            android:contentDescription="Flip camera" />

        <ImageButton
            android:id="@+id/btnRotate"
            android:layout_width="48dp"
            android:layout_height="48dp"
            android:layout_marginStart="8dp"
            android:background="@android:drawable/btn_default"
            android:src="@android:drawable/ic_menu_rotate"
            android:contentDescription="Rotate" />
    </LinearLayout>
</FrameLayout>
EOF
echo "✅ activity_main.xml created"

# 4. Create carousel_item.xml
echo "📄 Creating carousel_item.xml..."
cat > "$RES_PATH/layout/carousel_item.xml" << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<LinearLayout xmlns:android="http://schemas.android.com/apk/res/android"
    android:layout_width="wrap_content"
    android:layout_height="match_parent"
    android:orientation="vertical"
    android:gravity="center"
    android:padding="8dp">

    <ImageView
        android:id="@+id/shapePreview"
        android:layout_width="60dp"
        android:layout_height="60dp"
        android:scaleType="fitCenter"
        android:contentDescription="Shape preview" />

    <TextView
        android:id="@+id/shapeLabel"
        android:layout_width="wrap_content"
        android:layout_height="wrap_content"
        android:textSize="11sp"
        android:textColor="#FFFFFF"
        android:maxWidth="80dp"
        android:ellipsize="end"
        android:maxLines="1"
        android:layout_marginTop="4dp" />
</LinearLayout>
EOF
echo "✅ carousel_item.xml created"

# 5. Update AndroidManifest.xml to add camera permissions
echo "📝 Updating AndroidManifest.xml..."
if [ -f "$MANIFEST_PATH" ]; then
    # Backup original
    cp "$MANIFEST_PATH" "$MANIFEST_PATH.backup"
    
    # Check if permissions already exist
    if ! grep -q "android.permission.CAMERA" "$MANIFEST_PATH"; then
        # Add permissions after <manifest> tag
        sed -i '/<manifest/a\    <uses-permission android:name="android.permission.CAMERA" />\n    <uses-feature android:name="android.hardware.camera" android:required="false" />' "$MANIFEST_PATH"
        echo "✅ Camera permissions added to AndroidManifest.xml"
    else
        echo "✅ Camera permissions already exist"
    fi
else
    echo "⚠️  AndroidManifest.xml not found at $MANIFEST_PATH"
fi

# 6. Create MainActivity.kt
echo "📄 Creating MainActivity.kt..."
cat > "$PACKAGE_PATH/MainActivity.kt" << 'EOFMAIN'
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
EOFMAIN
echo "✅ MainActivity.kt created"

# 7. Create OverlayView.kt
echo "📄 Creating OverlayView.kt..."
cat > "$PACKAGE_PATH/OverlayView.kt" << 'EOFOVERLAY'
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
EOFOVERLAY
echo "✅ OverlayView.kt created"

echo ""
echo "✅ Setup complete!"
echo ""
echo "📋 Next steps:"
echo "1. Open project in Android Studio"
echo "2. Click 'Sync Project with Gradle Files'"
echo "3. Wait for dependencies to download"
echo "4. Run the app!"
echo ""
echo "💡 If you see any red errors after sync, try:"
echo "   File → Invalidate Caches → Invalidate and Restart"
