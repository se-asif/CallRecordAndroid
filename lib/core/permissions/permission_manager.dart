import 'package:permission_handler/permission_handler.dart';

class PermissionManager {
  static final List<Permission> requiredPermissions = [
    Permission.phone,
    // Permission.callLog, // If this is undefined, it might be due to package version or environment issues
    Permission.contacts,
    Permission.location,
    Permission.locationAlways,
    Permission.microphone,
  ];

  static Future<Map<Permission, PermissionStatus>> requestAll() async {
    Map<Permission, PermissionStatus> statuses = {};
    
    // Core permissions first (excluding background location)
    final corePermissions = [
      Permission.phone,
      Permission.contacts,
      Permission.microphone,
      Permission.location,
    ];

    for (var permission in corePermissions) {
      statuses[permission] = await permission.request();
      // Small delay between requests to avoid OS UI glitches
      await Future.delayed(const Duration(milliseconds: 300));
    }

    // Request background location only if foreground location is granted
    if (statuses[Permission.location]?.isGranted == true) {
      statuses[Permission.locationAlways] = await Permission.locationAlways.request();
    } else {
      statuses[Permission.locationAlways] = PermissionStatus.denied;
    }

    return statuses;
  }

  static Future<bool> checkAllGranted() async {
    // Check core functional permissions
    final essential = [
      Permission.phone,
      Permission.microphone,
      Permission.location,
    ];

    for (var permission in essential) {
      if (!await permission.isGranted) {
        return false;
      }
    }
    return true;
  }

  static Future<bool> handlePermission(Permission permission) async {
    final status = await permission.request();
    if (status.isPermanentlyDenied) {
      await openAppSettings();
      return false;
    }
    return status.isGranted;
  }
}
