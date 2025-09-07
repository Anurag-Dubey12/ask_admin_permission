import 'package:flutter/services.dart';

/**
 * Service class for managing device admin permissions
 * Provides high-level API for Flutter app to interact with admin functionality
 */
class AdminPermissionService {
  // Method channel for communicating with native Android code
  static const MethodChannel _channel = MethodChannel('device_admin');

  /**
   * Request admin permissions from user
   * Opens system dialog for user to grant admin privileges
   * Returns: true if request was initiated successfully
   */
  static Future<bool> enableAdmin() async {
    try {
      final bool result = await _channel.invokeMethod('enableAdmin');
      return result;
    } on PlatformException catch (e) {
      print("Error enabling admin: ${e.code} - ${e.message}");
      return false;
    }
  }

  /**
   * Programmatically disable admin permissions
   * Revokes admin access without user interaction
   * Returns: true if admin was successfully disabled
   */
  static Future<bool> disableAdmin() async {
    try {
      final bool result = await _channel.invokeMethod('disableAdmin');
      return result;
    } on PlatformException catch (e) {
      print("Error disabling admin: ${e.code} - ${e.message}");
      return false;
    }
  }

  /**
   * Check current admin permission status
   * Returns: true if app currently has admin privileges
   */
  static Future<bool> isAdmin() async {
    try {
      final bool result = await _channel.invokeMethod('isAdmin');
      return result;
    } on PlatformException catch (e) {
      print("Error checking admin status: ${e.code} - ${e.message}");
      return false;
    }
  }

  /**
   * Lock device immediately
   * Requires admin permissions to work
   * Returns: true if device was locked successfully
   * Throws: Exception if app doesn't have admin permissions
   */
  static Future<bool> lockDevice() async {
    try {
      final bool result = await _channel.invokeMethod('lockNow');
      return result;
    } on PlatformException catch (e) {
      if (e.code == 'NOT_ADMIN') {
        throw Exception('Admin permissions required to lock device');
      }
      print("Error locking device: ${e.code} - ${e.message}");
      return false;
    }
  }
}