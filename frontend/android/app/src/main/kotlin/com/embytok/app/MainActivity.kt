package com.embytok.app

import android.graphics.Rect
import android.media.audiofx.Equalizer
import android.os.Build
import android.os.Bundle
import android.app.PictureInPictureParams
import android.content.Intent
import android.util.Rational
import android.view.View
import androidx.core.view.WindowCompat
import com.ryanheise.audioservice.AudioServiceFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * 应用主 Activity。
 *
 * 全面屏手势适配 + 10 段均衡器（Android AudioEffect.Equalizer，绑定全局 audioSession=0）。
 *
 * 必须继承 AudioServiceFragmentActivity（而非 FlutterFragmentActivity/FlutterActivity），
 * 否则 audio_service 的 AudioService.init() 会抛 PlatformException。
 *
 * 系统手势排除（com.embytok/system_gesture）：
 * - setFullscreenExclusion(enabled: Boolean)
 *   全屏播放时排除屏幕左右边缘的返回手势区域，避免用户从边缘起手
 *   水平拖动进度时被系统返回手势抢占而退出全屏。退出全屏时清除。
 *   仅 Android 10+（API 29）支持，低版本自动忽略。
 */
class MainActivity : AudioServiceFragmentActivity() {

    private var equalizer: Equalizer? = null
    private val eqChannel = "com.embytok/equalizer"
    private val gestureChannel = "com.embytok/system_gesture"
    private val pipChannel = "embytok/pip"

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        WindowCompat.setDecorFitsSystemWindows(window, false)
    }

    /**
     * 深链热启动（移动端专项 #5）：App 已在运行（launchMode=singleTop）时，
     * 把 intent 中的 embytok:// URI 转发给 Flutter 导航。
     * go_router 13 的 GoRouterInformationProvider 监听 navigation channel 的
     * pushRouteInformation 自动导航；冷启动深链由 FlutterActivity 默认处理。
     */
    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        val uri = intent.data?.toString() ?: return
        flutterEngine?.navigationChannel?.pushRouteInformation(uri)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, eqChannel)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "init" -> {
                        try {
                            if (equalizer == null) {
                                equalizer = Equalizer(0, 0).apply { enabled = true }
                            }
                            result.success(mapOf(
                                "bands" to (equalizer?.numberOfBands ?: 0),
                                "min" to (equalizer?.bandLevelRange?.get(0)?.toInt() ?: 0),
                                "max" to (equalizer?.bandLevelRange?.get(1)?.toInt() ?: 0),
                                "freqs" to (0 until (equalizer?.numberOfBands ?: 0))
                                    .map { equalizer?.getCenterFreq(it.toShort()) ?: 0 }
                            ))
                        } catch (e: Exception) {
                            result.error("EQ_UNAVAILABLE", e.message, null)
                        }
                    }
                    "setBandLevel" -> {
                        val band = call.argument<Int>("band") ?: 0
                        val mb = call.argument<Int>("mb") ?: 0
                        try {
                            equalizer?.setBandLevel(band.toShort(), mb.toShort())
                            result.success(true)
                        } catch (e: Exception) {
                            result.error("EQ_FAIL", e.message, null)
                        }
                    }
                    "getBandLevel" -> {
                        val band = call.argument<Int>("band") ?: 0
                        result.success(equalizer?.getBandLevel(band.toShort())?.toInt() ?: 0)
                    }
                    "setEnabled" -> {
                        val on = call.argument<Boolean>("on") ?: true
                        equalizer?.enabled = on
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, gestureChannel)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "setFullscreenExclusion" -> {
                        val enabled = call.argument<Boolean>("enabled") ?: false
                        runOnUiThread { applyFullscreenGestureExclusion(enabled) }
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }

        // P0：画中画 PiP MethodChannel
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, pipChannel)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "isPipSupported" -> {
                        result.success(Build.VERSION.SDK_INT >= Build.VERSION_CODES.O)
                    }
                    "isInPip" -> {
                        result.success(if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                            isInPictureInPictureMode
                        } else false)
                    }
                    "enterPip" -> {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                            val params = PictureInPictureParams.Builder()
                                .setAspectRatio(Rational(16, 9))
                                .build()
                            enterPictureInPictureMode(params)
                            result.success(true)
                        } else {
                            result.error("PIP_UNSUPPORTED", "Android O+ required", null)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }

    /**
     * 全屏播放时排除左右边缘返回手势区域。
     * 边缘宽度 40dp，覆盖 Android 手势导航默认边缘宽度（约 20-32dp）。
     * 旋转后需重新调用（原生按当前窗口尺寸重算）。
     */
    private fun applyFullscreenGestureExclusion(enabled: Boolean) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) return
        val decorView: View = window.decorView
        val density = resources.displayMetrics.density
        // 优先取 decorView 实际宽高（边到边/分屏/小窗下贴合窗口）；未 attached 时回退 displayMetrics
        val screenWidth =
            if (decorView.width > 0) decorView.width else resources.displayMetrics.widthPixels
        val screenHeight =
            if (decorView.height > 0) decorView.height else resources.displayMetrics.heightPixels
        val edge = (40 * density).toInt().coerceAtMost(screenWidth / 4)
        val rects = if (enabled && edge > 0) {
            listOf(
                Rect(0, 0, edge, screenHeight),
                Rect(screenWidth - edge, 0, screenWidth, screenHeight)
            )
        } else {
            emptyList()
        }
        decorView.setSystemGestureExclusionRects(rects)
    }

    override fun onDestroy() {
        // 进程销毁前清空边缘手势排除矩形，避免残留到下次启动
        applyFullscreenGestureExclusion(false)
        equalizer?.release()
        equalizer = null
        super.onDestroy()
    }
}
