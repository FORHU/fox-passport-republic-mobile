import 'package:flutter_template/features/spaces/presentation/widgets/listing_labels.dart';
import 'package:flutter_template/l10n/generated/app_localizations_en.dart';
import 'package:flutter_test/flutter_test.dart';

/// Gear charged one price whatever the quantity is labelled as such
/// (api#859), not as a one-time price per item.
void main() {
  final l10n = AppLocalizationsEn();

  test('a flat rate reads as a flat rate', () {
    expect(listingRateLabel(l10n, 'flat'), 'Flat rate');
    expect(listingRateLabel(l10n, 'one_time'), 'One time');
    expect(listingRateLabel(l10n, 'daily'), l10n.listingRateDaily);
  });
}
