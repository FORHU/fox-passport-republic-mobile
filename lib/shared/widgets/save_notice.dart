import 'package:flutter/material.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/theme/tokens/colors.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// Says that something picked earlier is being saved, or couldn't be, with a
/// way to try again.
class SaveNotice extends StatelessWidget {
  const SaveNotice({
    required this.saving,
    required this.savingText,
    required this.failedText,
    required this.onRetry,
    this.message = '',
    super.key,
  });

  final bool saving;
  final String savingText;
  final String failedText;

  /// What the server said, shown under [failedText].
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.brMd,
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Expanded(
              child: saving
                  ? Text(savingText, style: AppTypography.body(size: 13))
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          failedText,
                          style: AppTypography.body(
                            size: 13,
                            color: AppColors.warning,
                          ),
                        ),
                        if (message.isNotEmpty)
                          Text(message, style: AppTypography.body(size: 12)),
                      ],
                    ),
            ),
            if (saving)
              const Padding(
                padding: EdgeInsets.all(12),
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.accent,
                  ),
                ),
              )
            else
              TextButton(
                onPressed: onRetry,
                style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                child: Text(context.l10n.retry),
              ),
          ],
        ),
      ),
    );
  }
}
