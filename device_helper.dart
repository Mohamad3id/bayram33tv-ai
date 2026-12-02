import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/widgets.dart';

class DeviceHelper {
  static Future<bool> detectIsAndroidTv() async {
    if (!Platform.isAndroid) return false;
    try {
      final deviceInfo = DeviceInfoPlugin();
      final androidInfo = await deviceInfo.androidInfo;
      return androidInfo.systemFeatures.contains('android.software.leanback') ||
          androidInfo.systemFeatures.contains('android.hardware.type.television');
    } catch (_) {
      return false;
    }
  }

  static bool isLargeScreen(BuildContext context) {
    return MediaQuery.of(context).size.width >= 800;
  }
}
