import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/my_qr/presentation/controllers/my_qr_controller.dart';
import 'package:flutter_template/shared/screen/screen_brightness_boost.dart';
import 'package:flutter_template/shared/widgets/app_state_view.dart';
import 'package:flutter_template/shared/widgets/buttons.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/colors.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:qr_flutter/qr_flutter.dart';

/// The citizen's own QR on a white tile. The door team scans it to check them
/// in; anyone else's camera opens their public page. "Replace my QR" makes a
/// new one and the old one stops working at once, so it asks first.
class MyQrPage extends ConsumerStatefulWidget {
  const MyQrPage({super.key});

  @override
  ConsumerState<MyQrPage> createState() => _MyQrPageState();
}

class _MyQrPageState extends ConsumerState<MyQrPage> {
  bool _replacing = false;

  Future<void> _replace() async {
    if (_replacing) return;
    final l10n = context.l10n;
    final sure = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(l10n.myQrReplaceTitle),
        content: Text(l10n.myQrReplaceBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(false),
            child: Text(l10n.myQrKeep),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(true),
            child: Text(
              l10n.myQrReplaceConfirm,
              style: const TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;

    setState(() => _replacing = true);
    final done = await ref.read(myQrControllerProvider.notifier).replace();
    if (!mounted) return;
    setState(() => _replacing = false);
    showTopToast(context, done ? l10n.myQrReplaced : l10n.myQrReplaceFailed);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final async = ref.watch(myQrControllerProvider);
    final name = ref.watch(authControllerProvider.select((s) => s.user?.name));

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        title: Text(l10n.myQrTitle, style: AppTypography.display(size: 20)),
      ),
      body: async.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.accent),
        ),
        error: (_, __) => AppStateView(
          kind: AppStateKind.error,
          title: l10n.apiLoadFailed,
          actionLabel: l10n.retry,
          onAction: () => ref.invalidate(myQrControllerProvider),
        ),
        data: (personal) => ListView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          children: [
            if (name != null && name.isNotEmpty)
              Text(
                name,
                textAlign: TextAlign.center,
                style: AppTypography.display(size: 24),
              ),
            const SizedBox(height: 20),
            Center(
              child: Container(
                key: const Key('my-qr-tile'),
                width: 260,
                height: 260,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.lightSurface,
                  borderRadius: BorderRadius.circular(16),
                ),
                // A dim screen is hard to scan at the door.
                child: BrightWhileVisible(
                  child: QrImageView(
                    key: ValueKey(personal.url),
                    data: personal.url,
                    padding: EdgeInsets.zero,
                    backgroundColor: AppColors.lightSurface,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              l10n.myQrHint,
              textAlign: TextAlign.center,
              style: AppTypography.body(color: AppColors.textMuted),
            ),
            const SizedBox(height: 28),
            SecondaryButton(
              label: l10n.myQrReplace,
              icon: Icons.refresh_rounded,
              onPressed: _replacing ? null : () => unawaited(_replace()),
            ),
          ],
        ),
      ),
    );
  }
}
