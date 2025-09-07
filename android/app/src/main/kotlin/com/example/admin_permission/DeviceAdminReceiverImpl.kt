package com.example.admin_permission

import android.app.admin.DeviceAdminReceiver
import android.content.Context
import android.content.Intent
import android.widget.Toast

/**
 * DeviceAdminReceiver handles admin permission lifecycle events
 * This class receives callbacks when admin permissions are granted/revoked
 */
class DeviceAdminReceiverImpl : DeviceAdminReceiver() {

    /**
     * Called when device admin is successfully enabled
     * Show user confirmation that admin privileges are active
     */
    override fun onEnabled(context: Context, intent: Intent) {
        Toast.makeText(context, "Device Admin enabled", Toast.LENGTH_SHORT).show()
    }

    /**
     * Called when device admin is disabled/revoked
     * Inform user that admin privileges are no longer active
     */
    override fun onDisabled(context: Context, intent: Intent) {
        Toast.makeText(context, "Device Admin disabled", Toast.LENGTH_SHORT).show()
    }

    /**
     * Called when user attempts to disable admin from system settings
     * Return warning message to display to user before disabling
     * This is your chance to explain why admin access is important
     */
    override fun onDisableRequested(context: Context, intent: Intent): CharSequence {
        return "Warning: Disabling admin will allow this app to be uninstalled and " +
               "remove device protection features."
    }
}