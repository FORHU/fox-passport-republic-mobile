import 'package:flutter_template/shared/location/address_locator.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geocoding/geocoding.dart';

DeviceAddress read(List<Placemark> marks) =>
    GeolocatorAddressLocator.addressFromPlacemarks(marks);

void main() {
  group('addressFromPlacemarks (mobile#796)', () {
    test('a Plus Code street with the whole address is left empty', () {
      final a = read([
        const Placemark(
          street: '4PQV+JGF, Old Albay District, Legazpi City, Albay, '
              'Philippines',
          subLocality: 'Old Albay District',
          locality: 'Legazpi City',
          subAdministrativeArea: 'Albay',
          administrativeArea: 'Bicol',
          postalCode: '4500',
          isoCountryCode: 'PH',
        ),
      ]);
      expect(a.street, isNull);
      expect(a.barangay, 'Old Albay District');
      expect(a.city, 'Legazpi City');
      expect(a.province, 'Albay');
      expect(a.postalCode, '4500');
    });

    test('a bare Plus Code is not a street', () {
      final a = read([
        const Placemark(street: '4PQV+JGF', isoCountryCode: 'PH'),
      ]);
      expect(a.street, isNull);
    });

    test('a street equal to the place name is not a street', () {
      final a = read([
        const Placemark(street: 'Legazpi City', locality: 'Legazpi City'),
      ]);
      expect(a.street, isNull);
    });

    test('a real road name is kept, with its number', () {
      final a = read([
        const Placemark(
          subThoroughfare: '12',
          thoroughfare: 'Rizal Street',
          street: '12 Rizal Street',
          locality: 'Legazpi City',
          subAdministrativeArea: 'Albay',
          administrativeArea: 'Bicol',
          isoCountryCode: 'PH',
        ),
      ]);
      expect(a.street, '12 Rizal Street');
    });

    test('a plain street line without a road field is kept', () {
      final a = read([
        const Placemark(street: 'Session Road', locality: 'Baguio City'),
      ]);
      expect(a.street, 'Session Road');
    });

    test('in the Philippines a region alone is not offered as a province', () {
      final a = read([
        const Placemark(
          locality: 'Legazpi City',
          administrativeArea: 'Bicol',
          isoCountryCode: 'PH',
        ),
      ]);
      expect(a.province, isNull);
      expect(a.city, 'Legazpi City');
    });

    test('elsewhere administrativeArea is still the province or state', () {
      final a = read([
        const Placemark(
          locality: 'Austin',
          subAdministrativeArea: 'Travis County',
          administrativeArea: 'Texas',
          isoCountryCode: 'US',
        ),
      ]);
      expect(a.province, 'Texas');
      expect(a.city, 'Austin');
    });

    test('later placemarks fill what earlier ones lack', () {
      final a = read([
        const Placemark(street: '4PQV+JGF', isoCountryCode: 'PH'),
        const Placemark(
          thoroughfare: 'Peñaranda Street',
          locality: 'Legazpi City',
          subAdministrativeArea: 'Albay',
          isoCountryCode: 'PH',
        ),
      ]);
      expect(a.street, 'Peñaranda Street');
      expect(a.province, 'Albay');
    });
  });
}
