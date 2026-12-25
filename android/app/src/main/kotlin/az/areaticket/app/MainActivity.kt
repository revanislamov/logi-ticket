package az.areaticket.app

import android.Manifest.permission.ACCESS_COARSE_LOCATION
import android.Manifest.permission.ACCESS_FINE_LOCATION
import android.content.pm.PackageManager.PERMISSION_GRANTED
import android.location.Location
import android.location.LocationListener
import android.location.LocationManager
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/** Yer yalnız işçi "Yerimi göndər" basanda, bir dəfə götürülür. Arxa fonda heç nə işləmir. */
class MainActivity : FlutterActivity() {
    private var pending: MethodChannel.Result? = null
    private var best: Location? = null
    private val handler = Handler(Looper.getMainLooper())
    private val locations by lazy { getSystemService(LOCATION_SERVICE) as LocationManager }

    // Android 11-dən əvvəl bu metodların hamısı yazılmalıdır, yoxsa tətbiq çökür.
    private val listener = object : LocationListener {
        override fun onLocationChanged(location: Location) {
            val old = best
            if (old == null || location.accuracy < old.accuracy) best = location
            if (location.accuracy <= GOOD_METERS) finishWithBest()
        }
        override fun onProviderEnabled(provider: String) {}
        override fun onProviderDisabled(provider: String) {}
        @Deprecated("Android 10 və əvvəli")
        override fun onStatusChanged(provider: String?, status: Int, extras: Bundle?) {}
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "az.areaticket.app/location")
            .setMethodCallHandler { call, result ->
                when {
                    call.method != "current" -> result.notImplemented()
                    pending != null -> result.error("busy", null, null)
                    else -> {
                        pending = result
                        if (granted(ACCESS_COARSE_LOCATION)) locate()
                        else requestPermissions(
                            arrayOf(ACCESS_FINE_LOCATION, ACCESS_COARSE_LOCATION), REQUEST,
                        )
                    }
                }
            }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int, permissions: Array<out String>, grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != REQUEST || pending == null) return
        if (granted(ACCESS_COARSE_LOCATION)) locate() else fail("denied")
    }

    override fun onDestroy() {
        fail("off")
        super.onDestroy()
    }

    private fun granted(permission: String) = checkSelfPermission(permission) == PERMISSION_GRANTED

    private fun locate() {
        best = null
        val wanted = buildList {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) add(LocationManager.FUSED_PROVIDER)
            add(LocationManager.NETWORK_PROVIDER)
            if (granted(ACCESS_FINE_LOCATION)) add(LocationManager.GPS_PROVIDER)
        }
        val enabled = wanted.filter { it in locations.allProviders && locations.isProviderEnabled(it) }
        if (enabled.isEmpty()) return fail("off")
        // Dəqiq yer gəlməsə, vaxt bitəndə ən yaxşısı göndərilir.
        handler.postDelayed(::finishWithBest, TIMEOUT_MS)
        try {
            for (provider in enabled) {
                locations.requestLocationUpdates(provider, 0L, 0f, listener, Looper.getMainLooper())
            }
        } catch (_: SecurityException) {
            fail("denied")
        }
    }

    private fun finishWithBest() {
        val point = best ?: return fail("off")
        take()?.success(
            mapOf(
                "lat" to point.latitude, "lng" to point.longitude,
                "accuracy" to point.accuracy.toDouble(),
            ),
        )
    }

    private fun fail(code: String) {
        take()?.error(code, null, null)
    }

    /** Dinləməni dayandırır, cavabı bir dəfə qaytarır. */
    private fun take(): MethodChannel.Result? {
        handler.removeCallbacksAndMessages(null)
        locations.removeUpdates(listener)
        return pending.also { pending = null }
    }

    private companion object {
        const val REQUEST = 7317
        const val GOOD_METERS = 50f
        const val TIMEOUT_MS = 15_000L
    }
}
