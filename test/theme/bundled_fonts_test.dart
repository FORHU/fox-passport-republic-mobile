import 'dart:io';

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/src/google_fonts_base.dart';
import 'package:google_fonts/src/google_fonts_family_with_variant.dart';
import 'package:google_fonts/src/google_fonts_variant.dart';

/// The type the app draws (`lib/theme/tokens/typography.dart`) must be in
/// `assets/google_fonts`, so no screen waits on, or falls back from, a
/// network fetch of its font.
void main() {
  final bundled = Directory('assets/google_fonts')
      .listSync()
      .map((f) => f.path.replaceAll(r'\', '/'))
      .toList();

  const used = <(String, List<int>, FontStyle)>[
    ('PlusJakartaSans', [400, 500, 600, 700, 800], FontStyle.normal),
    ('SpaceGrotesk', [500, 600, 700], FontStyle.normal),
    ('Archivo', [900], FontStyle.normal),
    ('SpaceMono', [400, 700], FontStyle.normal),
    ('CormorantGaramond', [600], FontStyle.italic),
  ];

  for (final (family, weights, style) in used) {
    for (final weight in weights) {
      test('$family $weight $style is bundled', () {
        final found = findFamilyWithVariantAssetPath(
          GoogleFontsFamilyWithVariant(
            family: family,
            googleFontsVariant: GoogleFontsVariant(
              fontWeight: FontWeight.values[weight ~/ 100 - 1],
              fontStyle: style,
            ),
          ),
          bundled,
        );
        expect(found, isNotNull);
      });
    }
  }
}
