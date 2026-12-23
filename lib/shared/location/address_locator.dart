import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/config/app_config.dart';
import 'package:flutter_template/shared/location/device_locator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

/// A street address, as far as it could be worked out. Any part may be null.
class DeviceAddress {
  const DeviceAddress({
    this.street,
    this.barangay,
    this.city,
    this.province,
    this.postalCode,
  });

  /// The house or unit number and the street, such as "12 Session Road".
  final String? street;
  final String? barangay;
  final String? city;
  final String? province;
  final String? postalCode;

  bool get isEmpty =>
      street == null &&
      barangay == null &&
      city == null &&
      province == null &&
      postalCode == null;

  /// Fills what this one lacks from [other].
  DeviceAddress orElse(DeviceAddress other) => DeviceAddress(
        street: street ?? other.street,
        barangay: barangay ?? other.barangay,
        city: city ?? other.city,
        province: province ?? other.province,
        postalCode: postalCode ?? other.postalCode,
      );
}

/// Where the device is as an address, or why it could not be found.
class AddressLookup {
  const AddressLookup(
    this.outcome, [
    this.address = const DeviceAddress(),
    this.lat,
    this.lng,
  ]);

  final LocateOutcome outcome;
  final DeviceAddress address;

  /// The position the address was read from; null when none was found.
  final double? lat;
  final double? lng;
}

/// Finds the address the device is at. An interface so tests need no
/// platform.
// ignore: one_member_abstracts
abstract class AddressLocator {
  Future<AddressLookup> current();
}

class GeolocatorAddressLocator implements AddressLocator {
  GeolocatorAddressLocator(this._device);

  final DeviceLocator _device;

  @override
  Future<AddressLookup> current() async {
    // Asks for permission the way the rest of the app does.
    final found = await _device.locate();
    if (!found.isOk) return AddressLookup(found.outcome);
    var lat = found.lat!;
    var lng = found.lng!;
    // That fix is only near enough for the city; a street needs a closer one.
    try {
      final precise = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );
      lat = precise.latitude;
      lng = precise.longitude;
    } on Object {
      // Keep the rough fix: the city and province are still right.
    }
    final native = kIsWeb ? const DeviceAddress() : await _native(lat, lng);
    var address = native;
    if (address.street == null || address.city == null) {
      address = address.orElse(await _mapbox(lat, lng));
    }
    if (address.city == null || address.province == null) {
      final place = await _device.placeAt(lat, lng);
      address = address.orElse(
        DeviceAddress(city: place.city, province: place.province),
      );
    }
    return AddressLookup(
      address.isEmpty ? LocateOutcome.failed : LocateOutcome.ok,
      address,
      lat,
      lng,
    );
  }

  Future<DeviceAddress> _native(double lat, double lng) async {
    try {
      final marks = await Geocoding().placemarkFromCoordinates(lat, lng);
      var address = const DeviceAddress();
      for (final mark in marks) {
        final number = _clean(mark.subThoroughfare);
        final road = _clean(mark.thoroughfare);
        final street = road == null
            ? _clean(mark.street)
            : [if (number != null) number, road].join(' ');
        address = address.orElse(
          DeviceAddress(
            street: street,
            barangay: _clean(mark.subLocality),
            city: _clean(mark.locality) ?? _clean(mark.subAdministrativeArea),
            province: _clean(mark.administrativeArea),
            postalCode: _clean(mark.postalCode),
          ),
        );
      }
      return address;
    } on Object {
      return const DeviceAddress();
    }
  }

  Future<DeviceAddress> _mapbox(double lat, double lng) async {
    final token = AppConfig.instance.mapboxToken;
    if (token.isEmpty) return const DeviceAddress();
    try {
      final response = await Dio().get<dynamic>(
        'https://api.mapbox.com/geocoding/v5/mapbox.places/$lng,$lat.json',
        queryParameters: {
          'types': 'address',
          'limit': 1,
          'access_token': token,
        },
        options: Options(receiveTimeout: const Duration(seconds: 6)),
      );
      final data = response.data;
      final features = data is Map ? data['features'] : null;
      if (features is! List || features.isEmpty) return const DeviceAddress();
      final feature = features.first;
      if (feature is! Map) return const DeviceAddress();
      String? barangay;
      String? city;
      String? province;
      String? postalCode;
      final context = feature['context'];
      if (context is List) {
        for (final entry in context) {
          if (entry is! Map) continue;
          final id = '${entry['id']}';
          final text = _clean(entry['text'] as String?);
          if (id.startsWith('neighborhood') || id.startsWith('locality')) {
            barangay ??= text;
          } else if (id.startsWith('place')) {
            city = text;
          } else if (id.startsWith('region')) {
            province = text;
          } else if (id.startsWith('postcode')) {
            postalCode = text;
          }
        }
      }
      final number = _clean('${feature['address'] ?? ''}');
      final road = _clean(feature['text'] as String?);
      return DeviceAddress(
        street:
            road == null ? null : [if (number != null) number, road].join(' '),
        barangay: barangay,
        city: city,
        province: province,
        postalCode: postalCode,
      );
    } on Object {
      return const DeviceAddress();
    }
  }

  static String? _clean(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }
}

final addressLocatorProvider = Provider<AddressLocator>(
  (ref) => GeolocatorAddressLocator(ref.watch(deviceLocatorProvider)),
);
