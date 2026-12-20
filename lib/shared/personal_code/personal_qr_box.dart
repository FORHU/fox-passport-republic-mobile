import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/shared/personal_code/personal_qr_provider.dart';
import 'package:flutter_template/shared/screen/screen_brightness_boost.dart';
import 'package:flutter_template/theme/tokens/colors.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:qr_flutter/qr_flutter.dart';

/// The citizen's own personal QR: the code the door scans at every event
/// (api#605), shown on a booking so nobody has to find My QR at the entrance.
/// [fallback] (a booking's old ticket code) shows only while the personal one
/// can't be had.
class PersonalQrBox extends ConsumerWidget {
  const PersonalQrBox({
    this.size = 148,
    this.fallback,
    this.isSample = false,
    super.key,
  });

  final double size;
  final String? fallback;

  /// A demo ticket: a drawing of a QR, never a real one.
  final bool isSample;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final personal = isSample ? null : ref.watch(myPersonalQrProvider);
    // While it loads, the plain QR icon stands in.
    final data = personal?.value ?? fallback;

    return Container(
      key: const ValueKey('ticket-qr'),
      width: size,
      height: size,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.lightSurface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: isSample || data == null
          ? const Icon(
              Icons.qr_code_2_rounded,
              size: 72,
              color: AppColors.onLightSurface,
            )
          // A dim screen is hard to scan at the door.
          : BrightWhileVisible(
              child: QrImageView(
                key: ValueKey(data),
                data: data,
                padding: EdgeInsets.zero,
                backgroundColor: AppColors.lightSurface,
              ),
            ),
    );
  }
}

/// A guest's QR for the door, with what it is. When it can't be had it says so
/// and offers another try, rather than leave a drawing nobody can scan.
class GuestQrPass extends ConsumerWidget {
  const GuestQrPass({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final fox = context.fox;
    final qr = ref.watch(myPersonalQrProvider);
    final failed = !qr.isLoading && qr.value == null;
    return Column(
      children: [
        Text(
          l10n.ticketPersonalQrTitle,
          textAlign: TextAlign.center,
          style: AppTypography.display(size: 18, color: fox.ink),
        ),
        const SizedBox(height: 16),
        if (failed) ...[
          Text(
            l10n.guestQrFailed,
            textAlign: TextAlign.center,
            style: AppTypography.body(color: fox.muted),
          ),
          TextButton(
            onPressed: () => ref.invalidate(myPersonalQrProvider),
            child: Text(l10n.retry),
          ),
        ] else
          const PersonalQrBox(size: 220),
        const SizedBox(height: 16),
        Text(
          l10n.ticketPersonalQrNote,
          textAlign: TextAlign.center,
          style: AppTypography.body(size: 13, color: fox.muted),
        ),
      ],
    );
  }
}
