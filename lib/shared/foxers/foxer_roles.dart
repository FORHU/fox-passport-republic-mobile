import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/theme/tokens/fox_colors.dart';

/// The roles a Passport can show (`HANDOFF.md` Phase 9). Mobile reads roles
/// as the API's strings; this is the one place they are mapped. `investor`
/// is not shown on mobile.
enum FoxerRole {
  venue('venueFoxer'),
  provider('providerFoxer'),
  event('eventFoxer'),

  /// An Event Coordinator: an assignment to an event or venue, not a space.
  coordinator('organizer');

  const FoxerRole(this.apiName);

  /// The role as the API names it.
  final String apiName;

  /// Every role in [roles] this app shows, once each, in the order given.
  static List<FoxerRole> of(Iterable<String> roles) => [
        for (final r in roles.toSet())
          for (final role in values)
            if (role.apiName == r) role,
      ];

  /// A Foxer role, with a space of its own; Coordinator is not one.
  bool get isFoxer => this != coordinator;

  String label(AppLocalizations l10n) => switch (this) {
        venue => l10n.messageRoleVenueFoxer,
        provider => l10n.foxerRoleProvider,
        event => l10n.messageRoleEventFoxer,
        coordinator => l10n.foxerRoleCoordinator,
      };

  FoxPair colors(FoxColors fox) => switch (this) {
        venue => fox.roleVenue,
        provider => fox.roleProvider,
        event => fox.roleEvent,
        coordinator => fox.roleCoordinator,
      };
}
