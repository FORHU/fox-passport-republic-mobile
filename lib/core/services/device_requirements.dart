import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// The least a phone needs for the app to run smoothly (mobile#585).
///
/// Android 8.0 is enforced by the build (`minSdk 26`), so the Play Store does
/// not offer the app to older versions. Memory and free storage cannot be
/// enforced by the build, so the app checks them at start.
///
/// A phone sold as "3 GB" reports a little less to the system (about 2.7 GB),
/// so the memory line sits below 3000 MB.
const int minTotalRamMb = 2600;
const int minFreeStorageMb = 1024;

/// What the phone has, in megabytes.
@immutable
class DeviceSpecs {
  const DeviceSpecs({required this.totalRamMb, required this.freeStorageMb});

  final int totalRamMb;
  final int freeStorageMb;
}

/// The requirements the phone does not meet, in plain words. Empty when it
/// meets all of them.
List<String> unmetRequirements(DeviceSpecs specs) {
  final ram = (specs.totalRamMb / 1024).toStringAsFixed(1);
  final free = (specs.freeStorageMb / 1024).toStringAsFixed(1);
  return [
    if (specs.totalRamMb < minTotalRamMb)
      'At least 3 GB of memory (this phone has $ram GB).',
    if (specs.freeStorageMb < minFreeStorageMb)
      'At least 1 GB of free storage (this phone has $free GB free).',
  ];
}

const _channel = MethodChannel('com.forhu.foxpassport/device');

/// Reads the phone's specs. Null off Android, or when they cannot be read, so a
/// failed check never locks anyone out.
Future<DeviceSpecs?> readDeviceSpecs() async {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return null;
  try {
    final data = await _channel.invokeMapMethod<String, int>('specs');
    if (data == null) return null;
    return DeviceSpecs(
      totalRamMb: data['totalRamMb'] ?? 1 << 30,
      freeStorageMb: data['freeStorageMb'] ?? 1 << 30,
    );
  } on Object {
    return null;
  }
}
