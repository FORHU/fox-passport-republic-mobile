import 'package:flutter/material.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/door_team/door_team.dart';
import 'package:flutter_template/shared/guests/guest.dart';
import 'package:flutter_test/flutter_test.dart';

/// mobile#594: a guest sees who runs the door (api#605).
void main() {
  group('parseDoorTeam', () {
    test('reads name, photo and role', () {
      expect(
        parseDoorTeam(const [
          {'name': 'Rina Cruz', 'photo': 'p.png', 'role': 'owner'},
          {'name': 'Ben', 'photo': null, 'role': 'venue_staff'},
          {'name': 'Mara', 'role': 'check_in_helper'},
          {'name': 'Ola', 'role': 'organizer'},
        ]),
        const [
          DoorTeamMember(
            name: 'Rina Cruz',
            role: DoorRole.owner,
            photo: 'p.png',
          ),
          DoorTeamMember(name: 'Ben', role: DoorRole.venueStaff),
          DoorTeamMember(name: 'Mara', role: DoorRole.checkInHelper),
          DoorTeamMember(name: 'Ola', role: DoorRole.organizer),
        ],
      );
    });

    test('is empty when the API sends none, and skips unreadable rows', () {
      expect(parseDoorTeam(null), isEmpty);
      expect(parseDoorTeam('x'), isEmpty);
      expect(
        parseDoorTeam(const [
          {'name': '', 'role': 'owner'},
          {'name': 'Who', 'role': 'wizard'},
          'nope',
        ]),
        isEmpty,
      );
    });
  });

  group('BookingGuests', () {
    Map<String, dynamic> booking({Object? doorTeam}) => {
          'userId': 'me',
          'status': 'confirmed',
          'startAt': '2099-01-01T00:00:00.000Z',
          'attendees': <Object>[],
          'guestCount': 2,
          if (doorTeam != null) 'doorTeam': doorTeam,
        };

    test('carries the door team the booker is sent', () {
      final list = BookingGuests.fromJson(
        booking(
          doorTeam: [
            {'name': 'Rina', 'role': 'owner'},
          ],
        ),
        'me',
      );
      expect(list.doorTeam.single.name, 'Rina');
    });

    test('has none for staff, who are not sent any', () {
      expect(BookingGuests.fromJson(booking(), 'staff').doorTeam, isEmpty);
    });
  });

  group('DoorTeamSection', () {
    Future<void> pump(WidgetTester tester, List<DoorTeamMember> team) =>
        tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(body: DoorTeamSection(team: team)),
          ),
        );

    testWidgets('lists each person with their part', (tester) async {
      await pump(tester, const [
        DoorTeamMember(name: 'Rina Cruz', role: DoorRole.owner),
        DoorTeamMember(name: 'Ben Uy', role: DoorRole.venueStaff),
        DoorTeamMember(name: 'Ola Ray', role: DoorRole.organizer),
      ]);

      expect(find.text('Who runs the door'), findsOneWidget);
      expect(find.text('Rina Cruz'), findsOneWidget);
      expect(find.text('Host'), findsOneWidget);
      expect(find.text('Venue staff'), findsOneWidget);
      expect(find.text('Organizer'), findsOneWidget);
    });

    testWidgets('shows nothing for an empty team', (tester) async {
      await pump(tester, const []);

      expect(find.text('Who runs the door'), findsNothing);
    });
  });
}
