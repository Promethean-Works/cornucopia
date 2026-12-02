import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';

/// What this phone can offer an on-device model.
class DeviceProfile {
  const DeviceProfile({
    required this.platform,
    this.ramBytes,
    this.androidSdk,
    this.abis = const [],
  });

  /// `android`, `ios` or `other`.
  final String platform;

  /// Physical RAM, or null when the OS would not say.
  final int? ramBytes;
  final int? androidSdk;
  final List<String> abis;

  /// Whether the LiteRT-LM runtime can load at all: Android needs API 30+ and
  /// a 64-bit ARM CPU; iOS is supported; anything else is not targeted.
  bool get canRunLocalModels => switch (platform) {
    'android' => (androidSdk ?? 0) >= 30 && abis.contains('arm64-v8a'),
    'ios' => true,
    _ => false,
  };

  static Future<DeviceProfile> detect() async {
    const mb = 1024 * 1024;
    try {
      final info = DeviceInfoPlugin();
      if (Platform.isAndroid) {
        final a = await info.androidInfo;
        return DeviceProfile(
          platform: 'android',
          ramBytes: a.physicalRamSize * mb,
          androidSdk: a.version.sdkInt,
          abis: a.supportedAbis,
        );
      }
      if (Platform.isIOS) {
        final i = await info.iosInfo;
        return DeviceProfile(platform: 'ios', ramBytes: i.physicalRamSize * mb);
      }
    } catch (_) {}
    return const DeviceProfile(platform: 'other');
  }
}
