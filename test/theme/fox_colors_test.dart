import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/theme/app_theme.dart';
import 'package:flutter_template/theme/tokens/fox_colors.dart';
import 'package:flutter_test/flutter_test.dart';

/// WCAG contrast ratio between two opaque colours.
double _contrast(Color a, Color b) {
  double lum(Color c) {
    double ch(double v) => v <= 0.03928
        ? v / 12.92
        : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
    return 0.2126 * ch(c.r) + 0.7152 * ch(c.g) + 0.0722 * ch(c.b);
  }

  final x = lum(a);
  final y = lum(b);
  return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
}

void main() {
  const text = 4.5; // WCAG 1.4.3, normal text
  const nonText = 3.0; // WCAG 1.4.11, borders and icons

  for (final (name, c) in [
    ('light', FoxColors.light),
    ('dark', FoxColors.dark),
  ]) {
    group('$name: text tokens on their backgrounds pass 4.5:1', () {
      final pairs = <String, (Color, Color)>{
        'ink on ground': (c.ink, c.ground),
        'ink on surface': (c.ink, c.surface),
        'muted on ground': (c.muted, c.ground),
        'muted on surface': (c.muted, c.surface),
        'onPrimary on primaryStrong': (c.onPrimary, c.primaryStrong),
        'primaryText on primarySoft': (c.primaryText, c.primarySoft),
        'primaryStrong on surface': (c.primaryStrong, c.surface),
        'socialText on goldSoft': (c.socialText, c.goldSoft),
        'successText on successSoft': (c.successText, c.successSoft),
        'danger on surface': (c.danger, c.surface),
        'surface text on an ink card': (c.surface, c.ink),
        'role citizen': (c.roleCitizen.foreground, c.roleCitizen.background),
        'role venue': (c.roleVenue.foreground, c.roleVenue.background),
        'role provider': (c.roleProvider.foreground, c.roleProvider.background),
        'role event': (c.roleEvent.foreground, c.roleEvent.background),
        'role coordinator': (
          c.roleCoordinator.foreground,
          c.roleCoordinator.background,
        ),
        'role gear': (c.roleGear.foreground, c.roleGear.background),
        'role service': (c.roleService.foreground, c.roleService.background),
        'role partner': (c.rolePartner.foreground, c.rolePartner.background),
        'rarity rare': (c.rarityRare.foreground, c.rarityRare.background),
        'rarity common': (c.rarityCommon.foreground, c.rarityCommon.background),
        'onMedia on mediaBg': (c.onMedia, c.mediaBg),
      };
      for (final MapEntry(key: label, value: (fg, bg)) in pairs.entries) {
        test(label, () {
          expect(_contrast(fg, bg), greaterThanOrEqualTo(text), reason: label);
        });
      }
    });

    test('$name: the field border stands out from the field and the page', () {
      expect(
        _contrast(c.inputBorder, c.surface),
        greaterThanOrEqualTo(nonText),
      );
      expect(
        _contrast(c.inputBorder, c.ground),
        greaterThanOrEqualTo(nonText),
      );
    });
  }

  test('the light palette is the one in HANDOFF §0.2', () {
    expect(FoxColors.light.primaryStrong, const Color(0xFFD1323F));
    expect(FoxColors.light.ink, const Color(0xFF1B1740));
    expect(FoxColors.light.ground, const Color(0xFFF7F6FF));
    expect(FoxColors.dark.ground, const Color(0xFF110E2B));
  });

  test('media tokens are the same in both modes', () {
    expect(FoxColors.dark.onMedia, FoxColors.light.onMedia);
    expect(FoxColors.dark.mediaBg, FoxColors.light.mediaBg);
  });

  test('lerp runs from light to dark', () {
    const l = FoxColors.light;
    const d = FoxColors.dark;
    expect(l.lerp(d, 0).ink, l.ink);
    expect(l.lerp(d, 1).ink, d.ink);
    expect(l.lerp(d, 1).roleVenue, d.roleVenue);
    expect(l.lerp(d, 0.5).ground, Color.lerp(l.ground, d.ground, 0.5));
    expect(l.lerp(null, 0.5), same(l));
  });

  test('copyWith replaces only what it is given', () {
    final c = FoxColors.light.copyWith(primary: const Color(0xFF000001));
    expect(c.primary, const Color(0xFF000001));
    expect(c.ink, FoxColors.light.ink);
    expect(c.roleEvent, FoxColors.light.roleEvent);
  });

  testWidgets('context.fox reads the theme, light by default', (tester) async {
    late FoxColors light;
    late FoxColors dark;
    late FoxColors bare;
    await tester.pumpWidget(
      Column(
        children: [
          MaterialApp(
            theme: AppTheme.light,
            home: Builder(
              builder: (context) {
                light = context.fox;
                return const SizedBox();
              },
            ),
          ),
          MaterialApp(
            theme: AppTheme.dark,
            home: Builder(
              builder: (context) {
                dark = context.fox;
                return const SizedBox();
              },
            ),
          ),
          MaterialApp(
            home: Builder(
              builder: (context) {
                bare = context.fox;
                return const SizedBox();
              },
            ),
          ),
        ],
      ),
    );
    expect(light, FoxColors.light);
    expect(dark, FoxColors.dark);
    expect(bare, FoxColors.light);
  });

  test('the light theme is light and carries its tokens', () {
    final theme = AppTheme.light;
    expect(theme.brightness, Brightness.light);
    expect(theme.scaffoldBackgroundColor, FoxColors.light.ground);
    expect(theme.colorScheme.primary, FoxColors.light.primaryStrong);
    expect(theme.extension<FoxColors>(), FoxColors.light);
  });

  test('tooltips are the ink chip, not Material grey', () {
    final theme = AppTheme.light;
    final decoration = theme.tooltipTheme.decoration! as BoxDecoration;
    expect(decoration.color, FoxColors.light.ink);
    expect(theme.tooltipTheme.textStyle?.color, FoxColors.light.surface);
  });
}
