import 'package:flutter/services.dart';

class BlockerService {
  static const _channel = MethodChannel('focus_app/blocker');

  static Future<bool> hasUsageAccess() async =>
      await _channel.invokeMethod<bool>('hasUsageAccess') ?? false;

  static Future<void> openUsageAccessSettings() =>
      _channel.invokeMethod('openUsageAccessSettings');

  static Future<bool> hasOverlayPermission() async =>
      await _channel.invokeMethod<bool>('hasOverlayPermission') ?? false;

  static Future<void> openOverlaySettings() =>
      _channel.invokeMethod('openOverlaySettings');
}