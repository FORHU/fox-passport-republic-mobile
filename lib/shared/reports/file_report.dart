import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/shared/reports/report_sheet.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';

/// What can be reported besides a post: a person, a venue, or a public
/// event by its booking's id (api#601).
enum ReportTarget {
  user,
  venue,
  event,

  /// A message in a chat I'm in; the API keeps what it said.
  message;

  /// How the API names it.
  String get wire => name;
}

/// Asks why, then files a report against [id]. Says whether it went through.
/// Resolves to true when the report was filed.
Future<bool> fileReport(
  BuildContext context,
  WidgetRef ref, {
  required ReportTarget target,
  required String id,
  required String title,
  List<String>? reasons,
}) async {
  final l10n = context.l10n;
  final reason = await showReportSheet(
    context,
    title: title,
    reasons: reasons,
  );
  if (reason == null || !context.mounted) return false;

  try {
    await ref.read(apiServiceProvider).post(ApiEndpoints.reports, {
      'targetType': target.wire,
      'targetId': id,
      'reason': reason,
    });
    if (context.mounted) showTopToast(context, l10n.republicReported);
    return true;
  } on Object catch (e) {
    if (context.mounted) {
      showTopToast(context, e is AppException ? e.message : l10n.reportFailed);
    }
    return false;
  }
}

/// The reasons a free public event can be reported for (api#601).
List<String> publicEventReportReasons(BuildContext context) {
  final l10n = context.l10n;
  return [
    l10n.reportReasonSpam,
    l10n.reportReasonUnsafe,
    l10n.reportReasonMisleading,
    l10n.republicReasonOther,
  ];
}
