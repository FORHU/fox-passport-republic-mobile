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

  group('Philippine areas (mobile#796)', () {
    Placemark ph({
      String? locality,
      String? sub,
      String? area,
      String? barangay,
      String? road,
    }) =>
        Placemark(
          thoroughfare: road,
          subLocality: barangay,
          locality: locality,
          subAdministrativeArea: sub,
          administrativeArea: area,
          isoCountryCode: 'PH',
        );

    test('Metro Manila: the province is Metro Manila, whatever its name', () {
      for (final area in [
        'Metro Manila',
        'National Capital Region',
        'NCR',
        'National Capital Region (NCR)',
      ]) {
        final a = read([
          ph(locality: 'Makati City', area: area, barangay: 'Poblacion'),
        ]);
        expect(a.province, 'Metro Manila', reason: area);
        expect(a.city, 'Makati City', reason: area);
        expect(a.barangay, 'Poblacion', reason: area);
      }
    });

    test('Metro Manila: a district is neither the province nor the city', () {
      final a = read([
        ph(locality: 'Taguig', sub: 'Fourth District', area: 'Metro Manila'),
      ]);
      expect(a.province, 'Metro Manila');
      expect(a.city, 'Taguig');

      final noCity = read([
        ph(sub: 'Capital District', area: 'National Capital Region'),
      ]);
      expect(noCity.province, 'Metro Manila');
      expect(noCity.city, isNull);
    });

    test('Metro Manila: a city given only as the sub-area is the city', () {
      final a = read([ph(sub: 'Quezon City', area: 'Metro Manila')]);
      expect(a.city, 'Quezon City');
      expect(a.province, 'Metro Manila');
    });

    test('an independent city keeps the province it sits in', () {
      final cebu = read([
        ph(locality: 'Cebu City', sub: 'Cebu', area: 'Central Visayas'),
      ]);
      expect(cebu.city, 'Cebu City');
      expect(cebu.province, 'Cebu');

      final baguio = read([
        ph(
          locality: 'Baguio',
          sub: 'Benguet',
          area: 'Cordillera Administrative Region',
        ),
      ]);
      expect(baguio.city, 'Baguio');
      expect(baguio.province, 'Benguet');
    });

    test('a city name in the sub-area is not offered as a province', () {
      for (final sub in ['Davao City', 'City of Davao', 'davao city']) {
        final a = read([ph(locality: 'Davao', sub: sub, area: 'Davao Region')]);
        expect(a.province, isNull, reason: sub);
        expect(a.city, 'Davao', reason: sub);
      }
    });

    test('a city named only in the sub-area is the city, not lost', () {
      for (final sub in ['City of Baguio', 'Baguio City']) {
        final a = read([
          ph(sub: sub, area: 'Cordillera Administrative Region'),
        ]);
        expect(a.city, sub, reason: sub);
        expect(a.province, isNull, reason: sub);
      }
    });

    test('the capital region in Filipino is Metro Manila', () {
      for (final area in ['Kalakhang Maynila', 'Pambansang Punong Rehiyon']) {
        final a = read([ph(locality: 'Lungsod Quezon', area: area)]);
        expect(a.province, 'Metro Manila', reason: area);
      }
    });

    test('a sub-area equal to the city is not a province', () {
      final a = read([ph(locality: 'Zamboanga City', sub: 'zamboanga city')]);
      expect(a.province, isNull);
    });

    test('a provincial city and a municipality read their province', () {
      final city = read([
        ph(locality: 'Legazpi City', sub: 'Albay', area: 'Bicol'),
      ]);
      expect(city.province, 'Albay');
      final town = read([
        ph(
          locality: 'Tabaco',
          sub: 'Albay',
          area: 'Bicol',
          barangay: 'Bacolod',
        ),
      ]);
      expect(town.city, 'Tabaco');
      expect(town.province, 'Albay');
      expect(town.barangay, 'Bacolod');
    });

    test('with only the region, no province is made up', () {
      final a = read([ph(locality: 'Tabaco', area: 'Bicol')]);
      expect(a.province, isNull);
      expect(a.city, 'Tabaco');
    });

    test('outside Metro Manila the sub-area is never the city', () {
      final a = read([ph(sub: 'Albay', area: 'Bicol')]);
      expect(a.city, isNull);
      expect(a.province, 'Albay');
    });

    test('a barangay that repeats the city is dropped', () {
      final a = read([
        ph(locality: 'Legazpi City', barangay: 'legazpi city', sub: 'Albay'),
      ]);
      expect(a.barangay, isNull);
      expect(a.city, 'Legazpi City');
    });

    test('an empty reading gives an empty address', () {
      expect(read([ph()]).isEmpty, isTrue);
      expect(read(const []).isEmpty, isTrue);
      expect(
        read([ph(locality: '  ', sub: ' ', area: ' ', barangay: '')]).isEmpty,
        isTrue,
      );
    });

    test(
      'outside the Philippines a district-like sub-area is still the city',
      () {
        final a = read([
          const Placemark(
            subAdministrativeArea: 'Lake District',
            administrativeArea: 'England',
            isoCountryCode: 'GB',
          ),
        ]);
        expect(a.city, 'Lake District');
        expect(a.province, 'England');
      },
    );
  });
}
