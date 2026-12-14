import 'package:flutter/material.dart';
import 'package:flutter_template/shared/widgets/animated_bottom_navigation.dart';
import 'package:flutter_template/shared/widgets/fox_bottom_nav.dart';
import 'package:flutter_template/theme/app_theme.dart';
import 'package:flutter_template/theme/tokens/fox_colors.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _bar({String? bookings, String? messages, ValueChanged<int>? onTap}) =>
    MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        bottomNavigationBar: FoxBottomNav(
          currentIndex: 0,
          onTap: onTap ?? (_) {},
          items: [
            const NavBarItem(
              label: 'Home',
              icon: Icons.home,
              activeIcon: Icons.home,
            ),
            const NavBarItem(
              label: 'Republic',
              icon: Icons.forum,
              activeIcon: Icons.forum,
            ),
            NavBarItem(
              label: 'Bookings',
              icon: Icons.event,
              activeIcon: Icons.event,
              badgeLabel: bookings,
            ),
            NavBarItem(
              label: 'Messages',
              icon: Icons.chat,
              activeIcon: Icons.chat,
              badgeLabel: messages,
            ),
            const NavBarItem(
              label: 'Passport',
              icon: Icons.person,
              activeIcon: Icons.person,
            ),
          ],
        ),
      ),
    );

void main() {
  testWidgets('a count badge is at least 18 x 18, in primaryStrong', (
    tester,
  ) async {
    await tester.pumpWidget(_bar(bookings: '2'));
    final size = tester.getSize(
      find.ancestor(of: find.text('2'), matching: find.byType(Container)).first,
    );
    expect(size.width, greaterThanOrEqualTo(18));
    expect(size.height, 18);
    final box = tester
        .widget<Container>(
          find
              .ancestor(of: find.text('2'), matching: find.byType(Container))
              .first,
        )
        .decoration! as BoxDecoration;
    expect(box.color, FoxColors.light.primaryStrong);
  });

  testWidgets('99+ grows the badge to the right of the icon', (tester) async {
    await tester.pumpWidget(_bar(messages: '99+'));
    final badge = tester.getRect(
      find
          .ancestor(of: find.text('99+'), matching: find.byType(Container))
          .first,
    );
    final cell = tester.getRect(find.byTooltip('Messages'));
    expect(badge.height, 18);
    expect(badge.width, greaterThan(18));
    // The count's left edge starts inside the icon, so it grows right.
    expect(badge.left, greaterThan(cell.center.dx - 12));
  });

  testWidgets('a pressed cell shows a soft pill behind the icon', (
    tester,
  ) async {
    await tester.pumpWidget(_bar());
    final press = await tester.startGesture(
      tester.getCenter(find.byTooltip('Republic')),
    );
    await tester.pump(const Duration(milliseconds: 100));

    final ink = tester.widget<InkWell>(
      find.descendant(
        of: find.byTooltip('Republic'),
        matching: find.byType(InkWell),
      ),
    );
    expect(ink.highlightColor, FoxColors.light.ground);
    expect(ink.customBorder, isA<StadiumBorder>());
    await press.up();
  });

  testWidgets('every cell is at least 48 x 48', (tester) async {
    await tester.pumpWidget(_bar());
    for (final label in [
      'Home',
      'Republic',
      'Bookings',
      'Messages',
      'Passport',
    ]) {
      final size = tester.getSize(find.byTooltip(label));
      expect(size.width, greaterThanOrEqualTo(48), reason: label);
      expect(size.height, greaterThanOrEqualTo(48), reason: label);
    }
  });
}
