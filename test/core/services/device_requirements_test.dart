import 'package:flutter_template/core/services/device_requirements.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a phone that meets every minimum has no problems', () {
    expect(
      unmetRequirements(
        const DeviceSpecs(totalRamMb: 2800, freeStorageMb: 5000),
      ),
      isEmpty,
    );
  });

  test('a 2 GB phone is refused for memory', () {
    final p = unmetRequirements(
      const DeviceSpecs(totalRamMb: 1800, freeStorageMb: 5000),
    );
    expect(p, hasLength(1));
    expect(p.single, contains('memory'));
  });

  test('a full phone is refused for storage', () {
    final p = unmetRequirements(
      const DeviceSpecs(totalRamMb: 4000, freeStorageMb: 300),
    );
    expect(p, hasLength(1));
    expect(p.single, contains('storage'));
  });

  test('both can be unmet', () {
    expect(
      unmetRequirements(const DeviceSpecs(totalRamMb: 1000, freeStorageMb: 10)),
      hasLength(2),
    );
  });
}
