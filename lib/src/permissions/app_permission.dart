import 'package:permission_handler/permission_handler.dart';

/// Kit-facing permission ids mapped onto [permission_handler].
enum AppPermission {
  camera,
  photos,
  microphone,
  location,
  locationWhenInUse,
  notifications,
  tracking,
  storage,
}

extension AppPermissionMapping on AppPermission {
  Permission get handlerPermission => switch (this) {
        AppPermission.camera => Permission.camera,
        AppPermission.photos => Permission.photos,
        AppPermission.microphone => Permission.microphone,
        AppPermission.location => Permission.location,
        AppPermission.locationWhenInUse => Permission.locationWhenInUse,
        AppPermission.notifications => Permission.notification,
        AppPermission.tracking => Permission.appTrackingTransparency,
        AppPermission.storage => Permission.storage,
      };
}

enum PermissionResult {
  granted,
  denied,
  permanentlyDenied,
  restricted,
  limited,
  provisional,
}

extension PermissionStatusMapping on PermissionStatus {
  PermissionResult toKitResult() => switch (this) {
        PermissionStatus.granted => PermissionResult.granted,
        PermissionStatus.denied => PermissionResult.denied,
        PermissionStatus.permanentlyDenied => PermissionResult.permanentlyDenied,
        PermissionStatus.restricted => PermissionResult.restricted,
        PermissionStatus.limited => PermissionResult.limited,
        PermissionStatus.provisional => PermissionResult.provisional,
      };
}
