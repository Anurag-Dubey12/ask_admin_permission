import 'package:flutter/material.dart';
import 'admin_permission_service.dart';

void main() {
  runApp(const AdminPermissionApp());
}

class AdminPermissionApp extends StatelessWidget {
  const AdminPermissionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Admin Permission Demo',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const AdminPermissionScreen(),
    );
  }
}

class AdminPermissionScreen extends StatefulWidget {
  const AdminPermissionScreen({super.key});

  @override
  State<AdminPermissionScreen> createState() => _AdminPermissionScreenState();
}

class _AdminPermissionScreenState extends State<AdminPermissionScreen> {
  bool _isAdmin = false;
  bool _isLoading = false;
  String _statusMessage = "Checking admin status...";

  @override
  void initState() {
    super.initState();
    _checkAdminStatus();
  }

  /**
   * Check current admin permission status and update UI
   */
  Future<void> _checkAdminStatus() async {
    setState(() {
      _isLoading = true;
      _statusMessage = "Checking admin status...";
    });

    try {
      final bool isAdmin = await AdminPermissionService.isAdmin();
      setState(() {
        _isAdmin = isAdmin;
        _statusMessage = isAdmin 
            ? "✅ Admin permissions enabled" 
            : "❌ Admin permissions disabled";
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _statusMessage = "Error checking status: $e";
        _isLoading = false;
      });
    }
  }

  /**
   * Request admin permissions from user
   */
  Future<void> _enableAdmin() async {
    setState(() {
      _isLoading = true;
      _statusMessage = "Requesting admin permissions...";
    });

    try {
      await AdminPermissionService.enableAdmin();
      _showSnackBar("Admin permission request sent. Please check system settings.");
      
      // Wait a moment then check status (user might have granted immediately)
      Future.delayed(const Duration(seconds: 2), () {
        _checkAdminStatus();
      });
    } catch (e) {
      setState(() {
        _statusMessage = "Failed to request admin permissions";
        _isLoading = false;
      });
      _showSnackBar("Error requesting admin permissions: $e");
    }
  }

  /**
   * Disable admin permissions programmatically
   */
  Future<void> _disableAdmin() async {
    setState(() {
      _isLoading = true;
      _statusMessage = "Disabling admin permissions...";
    });

    try {
      final bool success = await AdminPermissionService.disableAdmin();
      if (success) {
        _showSnackBar("Admin permissions disabled successfully");
        _checkAdminStatus();
      } else {
        setState(() {
          _statusMessage = "Failed to disable admin permissions";
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _statusMessage = "Error disabling admin permissions";
        _isLoading = false;
      });
      _showSnackBar("Error: $e");
    }
  }

  /**
   * Lock device using admin permissions
   */
  Future<void> _lockDevice() async {
    if (!_isAdmin) {
      _showSnackBar("Admin permissions required to lock device");
      return;
    }

    try {
      await AdminPermissionService.lockDevice();
      _showSnackBar("Device lock initiated");
    } catch (e) {
      _showSnackBar("Failed to lock device: $e");
    }
  }

  /**
   * Show snackbar message to user
   */
  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Device Admin Permissions'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Status indicator card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Icon(
                      _isAdmin ? Icons.security : Icons.security_outlined,
                      size: 48,
                      color: _isAdmin ? Colors.green : Colors.grey,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _statusMessage,
                      style: Theme.of(context).textTheme.bodyLarge,
                      textAlign: TextAlign.center,
                    ),
                    if (_isLoading)
                      const Padding(
                        padding: EdgeInsets.only(top: 16.0),
                        child: CircularProgressIndicator(),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Action buttons
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _enableAdmin,
                child: const Text('Enable Admin Permissions'),
              ),
            ),
            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading || !_isAdmin ? null : _disableAdmin,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                ),
                child: const Text('Disable Admin Permissions'),
              ),
            ),
            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading || !_isAdmin ? null : _lockDevice,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                ),
                child: const Text('Lock Device Now'),
              ),
            ),
            const SizedBox(height: 32),

            // Refresh status button
            TextButton(
              onPressed: _isLoading ? null : _checkAdminStatus,
              child: const Text('Refresh Status'),
            ),

            // Help text
            const Padding(
              padding: EdgeInsets.only(top: 24.0),
              child: Text(
                'Note: Admin permissions prevent app uninstallation and '
                'enable device control features. Use responsibly.',
                style: TextStyle(fontSize: 12, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}