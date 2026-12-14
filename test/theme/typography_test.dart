import 'package:flutter/painting.dart';
import 'package:flutter_template/theme/tokens/colors.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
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
