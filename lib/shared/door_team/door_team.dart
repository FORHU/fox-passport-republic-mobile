import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/shared/widgets/avatar_image.dart';
import 'package:flutter_template/theme/tokens/colors.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// The part someone plays at the door (api#605).
enum DoorRole { owner, organizer, checkInHelper, venueStaff }

/// One of the people who may check guests in: a name, a photo and the part
/// they play. The API never sends an id or a contact.
class DoorTeamMember extends Equatable {
  const DoorTeamMember({required this.name, required this.role, this.photo});

  final String name;
  final DoorRole role;
  final String? photo;

  @override
  List<Object?> get props => [name, role, photo];
}

/// Reads the API's `doorTeam`. Empty for a missing list, which is what staff
/// and people with no place on the booking get; a row it can't read is left
/// out rather than shown half-empty.
List<DoorTeamMember> parseDoorTeam(Object? json) {
  if (json is! List) return const [];
  return [
    for (final row in json)
      if (row is Map)
        if (_member(row) case final member?) member,
  ];
}

DoorTeamMember? _member(Map<dynamic, dynamic> row) {
  final name = row['name'];
  final role = switch (row['role']) {
    'owner' => DoorRole.owner,
    'organizer' => DoorRole.organizer,
    'check_in_helper' => DoorRole.checkInHelper,
    'venue_staff' => DoorRole.venueStaff,
    _ => null,
  };
  if (name is! String || name.trim().isEmpty || role == null) return null;
  final photo = row['photo'];
  return DoorTeamMember(
    name: name.trim(),
    role: role,
    photo: photo is String && photo.isNotEmpty ? photo : null,
  );
}

/// "Who runs the door": the people a guest can trust to check them in, so a
/// stranger with a phone can't pass as the door team. Nothing when [team] is
/// empty.
class DoorTeamSection extends StatelessWidget {
  const DoorTeamSection({required this.team, super.key});

  final List<DoorTeamMember> team;

  @override
  Widget build(BuildContext context) {
    if (team.isEmpty) return const SizedBox.shrink();
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.brCard,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.doorTeamTitle, style: AppTypography.display()),
          const SizedBox(height: 2),
          Text(
            l10n.doorTeamHint,
            style: AppTypography.body(size: 12, color: AppColors.textMuted),
          ),
          const SizedBox(height: 8),
          for (final member in team)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  ExcludeSemantics(
                    child: AvatarImage(
                      url: member.photo,
                      radius: 18,
                      fallback: Text(
                        member.name.characters.first.toUpperCase(),
                        style: AppTypography.display(size: 13),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      member.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.display(size: 15),
                    ),
                  ),
                  Text(
                    switch (member.role) {
                      DoorRole.owner => l10n.doorRoleOwner,
                      DoorRole.organizer => l10n.doorRoleOrganizer,
                      DoorRole.checkInHelper => l10n.doorRoleHelper,
                      DoorRole.venueStaff => l10n.doorRoleVenue,
                    },
                    style: AppTypography.body(size: 12),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
