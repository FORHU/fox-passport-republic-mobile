import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/shared/location/device_locator.dart';

/// Why "Near you" could not be turned on.
enum ViewerPlaceFailure { denied, unknown }

/// Where the viewer is, for ordering reels by place (api#646). Null until
/// they choose "Near you": finding it opens the permission prompt, so it is
/// only done on that choice, never on its own.
class ViewerPlaceNotifier extends Notifier<DevicePlace?> {
  @override
  DevicePlace? build() => null;

  /// Finds the place and keeps it. Returns null on success, or why not; the
  /// reels stay as they were then.
  Future<ViewerPlaceFailure?> find() async {
    final locator = ref.read(deviceLocatorProvider);
    final located = await locator.locate();
    if (!located.isOk) {
      return located.outcome == LocateOutcome.failed
          ? ViewerPlaceFailure.unknown
          : ViewerPlaceFailure.denied;
    }
    final place = await locator.placeAt(located.lat!, located.lng!);
    // The country is what the server needs; the city and province refine it.
    if (place.countryCode == null) return ViewerPlaceFailure.unknown;
    if (!ref.mounted) return null;
    state = place;
    return null;
  }

  void clear() => state = null;
}

final viewerPlaceProvider = NotifierProvider<ViewerPlaceNotifier, DevicePlace?>(
  ViewerPlaceNotifier.new,
);
