import 'package:flutter/material.dart';
import 'package:flutter_template/theme/tokens/colors.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('label is Space Mono 700, 11px, letter-spacing 1.3', () {
    final s = AppTypography.label();
    expect(s.fontFamily, startsWith('SpaceMono'));
    expect(s.fontWeight, FontWeight.w700);
    expect(s.fontSize, 11);
    expect(s.letterSpacing, 1.3);
  });

  test('body text has a 1.45 line height', () {
    final s = AppTypography.bodyText(color: Colors.black);
    expect(s.fontFamily, startsWith('PlusJakartaSans'));
    expect(s.fontWeight, FontWeight.w500);
    expect(s.height, 1.45);
    expect(AppTypography.textTheme.bodyMedium!.height, 1.45);
  });

  test('the type scale matches the Night out table', () {
    const c = Colors.black;
    void check(TextStyle s, String family, double size, FontWeight w) {
      expect(s.fontFamily, startsWith(family));
      expect(s.fontSize, size);
      expect(s.fontWeight, w);
    }

    check(
      AppTypography.screenTitle(color: c),
      'SpaceGrotesk',
      24,
      FontWeight.w700,
    );
    check(
      AppTypography.sheetTitle(color: c),
      'SpaceGrotesk',
      18,
      FontWeight.w700,
    );
    check(
      AppTypography.sectionTitle(color: c),
      'SpaceGrotesk',
      16,
      FontWeight.w700,
    );
    check(
      AppTypography.cardTitle(color: c),
      'SpaceGrotesk',
      14,
      FontWeight.w700,
    );
    check(AppTypography.button(color: c), 'SpaceGrotesk', 14, FontWeight.w700);
    check(
      AppTypography.bigNumber(color: c),
      'SpaceGrotesk',
      26,
      FontWeight.w700,
    );
    expect(AppTypography.bigNumber(color: c).height, 1.1);
    check(
      AppTypography.caption(color: c),
      'PlusJakartaSans',
      12,
      FontWeight.w500,
    );
    check(
      AppTypography.avatarInitial(color: c, avatarSize: 50),
      'Archivo',
      20,
      FontWeight.w900,
    );
  });

  test('every family and weight loads from the bundled files', () async {
    // With runtime fetching off (flutter_test_config.dart) a missing file
    // makes these throw, so this fails if a font was not bundled.
    AppTypography.textTheme;
    AppTypography.hero();
    AppTypography.label();
    AppTypography.display();
    AppTypography.body();
    AppTypography.body(weight: FontWeight.w600);
    AppTypography.body(weight: FontWeight.w700);
    AppTypography.script();
    AppTypography.avatarInitial(color: Colors.black, avatarSize: 40);
    await TestWidgetsFlutterBinding.instance.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
  });

  test('semibold and bolder body text defaults to ink', () {
    for (final weight in [FontWeight.w600, FontWeight.w700, FontWeight.w800]) {
      expect(
        AppTypography.body(weight: weight).color,
        AppColors.textPrimary,
        reason: '$weight',
      );
    }
  });

  test('regular body text stays secondary, and a colour always wins', () {
    expect(AppTypography.body().color, AppColors.textSecondary);
    expect(
      AppTypography.body(weight: FontWeight.w700, color: AppColors.error).color,
      AppColors.error,
    );
  });
}
