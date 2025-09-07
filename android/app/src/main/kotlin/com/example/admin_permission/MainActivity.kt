package com.example.admin_permission

import android.app.admin.DevicePolicyManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    private val CHANNEL = "device_admin"
    private lateinit var dpm: DevicePolicyManager
    private lateinit var adminComponent: ComponentName

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // Initialize Device Policy Manager and Admin Component
        dpm = getSystemService(Context.DEVICE_POLICY_SERVICE) as DevicePolicyManager
        adminComponent = ComponentName(this, DeviceAdminReceiverImpl::class.java)

        // Set up method channel for Flutter-Android communication
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    /**
                     * Enable admin permissions
                     * Launches system dialog to request admin privileges
                     */
                    "enableAdmin" -> {
                        val intent = Intent(DevicePolicyManager.ACTION_ADD_DEVICE_ADMIN).apply {
                            putExtra(DevicePolicyManager.EXTRA_DEVICE_ADMIN, adminComponent)
                            putExtra(
                                DevicePolicyManager.EXTRA_ADD_EXPLANATION,
                                "This app requires device admin to protect against " +
                                "uninstallation and enable security features."
                            )
                        }
                        startActivity(intent)
                        result.success(true)
                    }

                    /**
                     * Disable admin permissions
                     * Programmatically revokes admin access
                     */
                    "disableAdmin" -> {
                        if (dpm.isAdminActive(adminComponent)) {
                            dpm.removeActiveAdmin(adminComponent)
                            result.success(true)
                        } else {
                            result.success(false)
                        }
                    }

                    /**
                     * Check if app currently has admin permissions
                     * Returns boolean status
                     */
                    "isAdmin" -> {
                        val isAdmin = dpm.isAdminActive(adminComponent)
                        result.success(isAdmin)
                    }

                    /**
                     * Lock device immediately
                     * Only works if app has admin permissions
                     */
                    "lockNow" -> {
                        if (dpm.isAdminActive(adminComponent)) {
                            dpm.lockNow()
                            result.success(true)
                        } else {
                            result.error("NOT_ADMIN", "App is not device admin", null)
                        }
                    }

                    else -> result.notImplemented()
                }
            }
    }
}