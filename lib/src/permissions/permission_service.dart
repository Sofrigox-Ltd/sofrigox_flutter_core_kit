import 'package:flutter/widgets.dart';
import 'package:permission_handler/permission_handler.dart' as ph;

import 'app_permission.dart';

/// Single entry for check/request. Host may pass an optional rationale UI.
class PermissionService {
  const PermissionService();

  Future<PermissionResult> status(AppPermission permission) async {
    final s = await permission.handlerPermission.status;
    return s.toKitResult();
  }

  /// Checks status; requests when needed; never throws.
  ///
  /// If [rationale] is set and status is denied (not permanently), it is shown
  /// before the system dialog. Return `false` from the rationale future to abort.
  Future<PermissionResult> ensure(
    AppPermission permission, {
    Future<bool> Function(BuildContext context)? rationale,
    BuildContext? context,
  }) async {
    final p = permission.handlerPermission;
    var status = await p.status;
    if (status.isGranted || status.isLimited || status.isProvisional) {
      return status.toKitResult();
    }
    if (status.isPermanentlyDenied || status.isRestricted) {
      return status.toKitResult();
    }

    if (rationale != null && context != null && context.mounted) {
      final proceed = await rationale(context);
      if (!proceed) return PermissionResult.denied;
    }

    status = await p.request();
    return status.toKitResult();
  }

  Future<bool> openSettings() => ph.openAppSettings();
}
