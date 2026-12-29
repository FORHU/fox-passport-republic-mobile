import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/shared/tickets/booking_problem_report.dart';
import 'package:flutter_template/shared/tickets/booking_problems_repository.dart';
import 'package:flutter_template/shared/tickets/ticket.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

class BookingProblemCard extends ConsumerStatefulWidget {
  const BookingProblemCard({required this.ticket, super.key});

  final Ticket ticket;

  @override
  ConsumerState<BookingProblemCard> createState() => _BookingProblemCardState();
}

class _BookingProblemCardState extends ConsumerState<BookingProblemCard> {
  static const _reportable = {'confirmed', 'active', 'completed'};
  static const _maxDetails = 2000;

  final _detailsController = TextEditingController();
  bool _writing = false;
  bool _sending = false;
  String? _submitError;

  @override
  void dispose() {
    _detailsController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final details = _detailsController.text.trim();
    if (details.isEmpty || details.length > _maxDetails || _sending) return;
    setState(() {
      _sending = true;
      _submitError = null;
    });
    try {
      await ref
          .read(bookingProblemsRepositoryProvider)
          .report(widget.ticket.id, details);
      if (!mounted) return;
      _detailsController.clear();
      setState(() {
        _sending = false;
        _writing = false;
      });
      ref.invalidate(bookingProblemsProvider(widget.ticket.id));
    } on AppException catch (error) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _submitError = error.message;
      });
    } on Object {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _submitError = context.l10n.bookingProblemSendFailed;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.ticket.isSample) return const SizedBox.shrink();
    final l10n = context.l10n;
    final fox = context.fox;
    ref.watch(bookingProblemsRealtimeProvider(widget.ticket.id));
    final reports = ref.watch(bookingProblemsProvider(widget.ticket.id));

    return reports.when(
      loading: () => const SizedBox.shrink(),
      error: (error, stackTrace) => _CardSurface(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.bookingProblemTitle,
              style: AppTypography.sectionTitle(color: fox.ink),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.bookingProblemLoadFailed,
              style: AppTypography.bodyText(color: fox.muted),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              key: const Key('booking-problem-retry'),
              onPressed: () =>
                  ref.invalidate(bookingProblemsProvider(widget.ticket.id)),
              child: Text(l10n.retry),
            ),
          ],
        ),
      ),
      data: (items) {
        // The API returns 404 when this booking isn't available to the booker.
        if (items == null) return const SizedBox.shrink();
        final reports = items;
        final canReport = _reportable.contains(widget.ticket.status) &&
            !reports.any((report) => report.status == 'open');
        if (!canReport && reports.isEmpty) return const SizedBox.shrink();

        return _CardSurface(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.bookingProblemTitle,
                style: AppTypography.sectionTitle(color: fox.ink),
              ),
              if (reports.isNotEmpty) ...[
                const SizedBox(height: 12),
                for (final report in reports) ...[
                  _ReportSummary(report: report),
                  const SizedBox(height: 8),
                ],
              ],
              if (canReport && !_writing) ...[
                Text(
                  l10n.bookingProblemPrompt,
                  style: AppTypography.bodyText(color: fox.muted),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  key: const Key('booking-problem-open'),
                  onPressed: () => setState(() {
                    _writing = true;
                    _submitError = null;
                  }),
                  child: Text(l10n.bookingProblemReport),
                ),
              ],
              if (canReport && _writing) ...[
                const SizedBox(height: 8),
                TextField(
                  key: const Key('booking-problem-details'),
                  controller: _detailsController,
                  minLines: 3,
                  maxLines: 6,
                  maxLength: _maxDetails,
                  textCapitalization: TextCapitalization.sentences,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: l10n.bookingProblemDetailsLabel,
                    helperText: l10n.bookingProblemVisibilityHint,
                    alignLabelWithHint: true,
                  ),
                ),
                if (_submitError case final message?) ...[
                  const SizedBox(height: 4),
                  Text(
                    message,
                    key: const Key('booking-problem-error'),
                    style: AppTypography.bodyText(color: fox.danger),
                  ),
                ],
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton(
                      key: const Key('booking-problem-submit'),
                      onPressed:
                          _sending || _detailsController.text.trim().isEmpty
                              ? null
                              : _submit,
                      child: Text(
                        _sending
                            ? l10n.bookingProblemSending
                            : l10n.bookingProblemSend,
                      ),
                    ),
                    TextButton(
                      onPressed: _sending
                          ? null
                          : () => setState(() {
                                _writing = false;
                                _submitError = null;
                              }),
                      child: Text(l10n.bookingProblemNotNow),
                    ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _ReportSummary extends StatelessWidget {
  const _ReportSummary({required this.report});

  final BookingProblemReport report;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final status = switch (report.status) {
      'upheld' => l10n.bookingProblemUpheld,
      'dismissed' => l10n.bookingProblemDismissed,
      _ => l10n.bookingProblemOpen,
    };
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: fox.surface,
        borderRadius: AppRadius.brSm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(status, style: AppTypography.label(color: fox.ink)),
          if (report.createdAt case final DateTime createdAt) ...[
            const SizedBox(height: 2),
            Text(
              l10n.bookingProblemReportedOn(
                MaterialLocalizations.of(context).formatShortDate(createdAt),
              ),
              style: AppTypography.caption(color: fox.muted),
            ),
          ],
          const SizedBox(height: 8),
          Text(report.details, style: AppTypography.bodyText(color: fox.ink)),
          if (report.status == 'open') ...[
            const SizedBox(height: 8),
            Text(
              l10n.bookingProblemUnderReview,
              style: AppTypography.bodyText(color: fox.muted),
            ),
          ] else if (report.decision case final decision?
              when decision.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              l10n.bookingProblemAnswer(decision),
              style: AppTypography.bodyText(color: fox.ink),
            ),
          ],
        ],
      ),
    );
  }
}

class _CardSurface extends StatelessWidget {
  const _CardSurface({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: fox.surface,
        borderRadius: AppRadius.brMd,
      ),
      child: child,
    );
  }
}
