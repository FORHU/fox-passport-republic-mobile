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
    final (native, inPh) =
        kIsWeb ? (const DeviceAddress(), false) : await _native(lat, lng);
    var address = native;
    if (address.street == null || address.city == null) {
      address = address.orElse(await _mapbox(lat, lng));
    }
    if (address.city == null || address.province == null) {
      final place = await _device.placeAt(lat, lng);
      // That lookup's province is the region in the Philippines (#796).
      address = address.orElse(
        DeviceAddress(city: place.city, province: inPh ? null : place.province),
      );
    }
    return AddressLookup(
      address.isEmpty ? LocateOutcome.failed : LocateOutcome.ok,
      address,
      lat,
      lng,
    );
  }

  /// The phone's own reading, and whether it places the device in the
  /// Philippines.
  Future<(DeviceAddress, bool)> _native(double lat, double lng) async {
    try {
      final marks = await Geocoding().placemarkFromCoordinates(lat, lng);
      final inPh = marks.any(
        (m) => _clean(m.isoCountryCode)?.toUpperCase() == 'PH',
      );
      return (addressFromPlacemarks(marks), inPh);
    } on Object {
      return (const DeviceAddress(), false);
    }
  }

  /// The address the phone's geocoder gave, read the same way on every
  /// device (mobile#796).
  ///
  /// - With no road name, Android's `street` is often a Plus Code
  ///   ("4PQV+JGF") or the whole address line; neither is a street, so the
  ///   street is left for the host to type.
  /// - In the Philippines `administrativeArea` is the region (Bicol) and
  ///   `subAdministrativeArea` the province (Albay), so the province is read
  ///   from the latter and a region alone is not offered as a province.
  /// - The capital region has no provinces: its addresses use "Metro Manila"
  ///   as the province, and its `subAdministrativeArea` is a district
  ///   ("Fourth District") or the city itself, never a province.
  /// - A province is never made up: with none in the reading, it stays empty.
  @visibleForTesting
  static DeviceAddress addressFromPlacemarks(List<Placemark> marks) {
    var address = const DeviceAddress();
    for (final mark in marks) {
      final number = _clean(mark.subThoroughfare);
      final road = _clean(mark.thoroughfare);
      final ph = _clean(mark.isoCountryCode)?.toUpperCase() == 'PH';
      final sub = _clean(mark.subAdministrativeArea);
      final capital = ph && _isCapitalRegion(_clean(mark.administrativeArea));
      final String? city;
      if (!ph) {
        city = _clean(mark.locality) ?? sub;
      } else if (capital) {
        city = _clean(mark.locality) ?? (_isDistrict(sub) ? null : sub);
      } else {
        // A city named only in the sub-area ("City of Baguio") is the city.
        city = _clean(mark.locality) ??
            (sub != null && _isCityName(sub) ? sub : null);
      }
      var barangay = _clean(mark.subLocality);
      if (barangay != null && _same(barangay, city)) barangay = null;
      final street = road != null
          ? [if (number != null) number, road].join(' ')
          : _streetOnly(_clean(mark.street), [city, barangay]);
      final String? province;
      if (!ph) {
        province = _clean(mark.administrativeArea);
      } else if (capital) {
        province = metroManila;
      } else if (sub == null ||
          _same(sub, city) ||
          _isDistrict(sub) ||
          _isCityName(sub)) {
        province = null;
      } else {
        province = sub;
      }
      address = address.orElse(
        DeviceAddress(
          street: street,
          barangay: barangay,
          city: city,
          province: province,
          postalCode: _clean(mark.postalCode),
        ),
      );
    }
    return address;
  }

  /// What addresses in the capital region give as their province.
  static const metroManila = 'Metro Manila';

  /// "Metro Manila", "National Capital Region", "NCR" or
  /// "National Capital Region (NCR)", or in Filipino "Kalakhang Maynila" or
  /// "Pambansang Punong Rehiyon".
  static bool _isCapitalRegion(String? area) {
    if (area == null) return false;
    final s = area.toLowerCase();
    return s.contains('metro manila') ||
        s.contains('national capital region') ||
        s.contains('kalakhang maynila') ||
        s.contains('pambansang punong rehiyon') ||
        RegExp(r'\bncr\b').hasMatch(s);
  }

  /// "First District", "4th District", "Capital District": a part of the
  /// capital region, not a province or a city.
  static bool _isDistrict(String? value) =>
      value != null &&
      RegExp(r'\bdistrict\b', caseSensitive: false).hasMatch(value);

  /// "Baguio City" or "City of Baguio": a city's name, so not a province.
  static bool _isCityName(String value) =>
      RegExp(r'(^city of\b|\bcity$)', caseSensitive: false).hasMatch(value);

  static bool _same(String a, String? b) =>
      b != null && a.toLowerCase() == b.toLowerCase();

  /// [value] when it names a street, not a Plus Code, a whole address line or
  /// just the place's own name.
  static String? _streetOnly(String? value, List<String?> place) {
    if (value == null) return null;
    if (_plusCode.hasMatch(value) || value.contains(',')) return null;
    if (place.contains(value)) return null;
    return value;
  }

  // Open Location Code alphabet: short ("4PQV+JGF") or full codes.
  static final _plusCode = RegExp(
    r'(^|\s)[23456789CFGHJMPQRVWX]{2,8}\+[23456789CFGHJMPQRVWX]{0,3}(\s|$)',
    caseSensitive: false,
  );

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
