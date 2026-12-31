import 'package:flutter_template/l10n/generated/app_localizations_en.dart';
import 'package:flutter_template/shared/foxers/foxer_roles.dart';
import 'package:flutter_template/theme/tokens/fox_colors.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reads the API role strings once each, in order, without investor', () {
    expect(
      FoxerRole.of(['eventFoxer', 'investor', 'venueFoxer', 'eventFoxer']),
      [FoxerRole.event, FoxerRole.venue],
    );
    expect(FoxerRole.of(['eventCoordinator']), [FoxerRole.coordinator]);
    expect(FoxerRole.of(const []), isEmpty);
  });

  test('every role has a label and its role colours', () {
    final l10n = AppLocalizationsEn();
    expect(FoxerRole.venue.label(l10n), 'Venue Foxer');
    expect(FoxerRole.provider.label(l10n), 'Provider Foxer');
    expect(FoxerRole.event.label(l10n), 'Event Foxer');
    expect(FoxerRole.coordinator.label(l10n), 'Coordinator');
    expect(FoxerRole.venue.colors(FoxColors.light), FoxColors.light.roleVenue);
    expect(FoxerRole.coordinator.isFoxer, isFalse);
    expect(FoxerRole.provider.isFoxer, isTrue);
  });
}
