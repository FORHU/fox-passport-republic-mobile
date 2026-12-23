import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/config/app_config.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/event_chat/event_chat_card.dart';
import 'package:flutter_template/shared/event_chat/event_chat_repository.dart';
import 'package:flutter_template/shared/public_events/public_event.dart';
import 'package:flutter_template/shared/public_events/public_events_repository.dart';
import 'package:flutter_template/shared/reports/file_report.dart';
import 'package:flutter_template/shared/widgets/app_state_view.dart';
import 'package:flutter_template/shared/widgets/buttons.dart';
import 'package:flutter_template/shared/widgets/loading_outlines.dart';
import 'package:flutter_template/shared/widgets/photo_box.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/colors.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:qr_flutter/qr_flutter.dart';

/// One free event (screens 11, 12 and 13 of the public-events design): its
/// details and Join; once joined, the ticket and full address with a way to
/// give the spot up; when full, a pointer to the other events.
class PublicEventPage extends ConsumerStatefulWidget {
  const PublicEventPage({required this.eventId, super.key});

  final String eventId;

  @override
  ConsumerState<PublicEventPage> createState() => _PublicEventPageState();
}

class _PublicEventPageState extends ConsumerState<PublicEventPage> {
  bool _busy = false;

  /// Copies the event's link, as profiles and posts do (mobile#577). The
  /// link opens the event in the app; the website's page comes later.
  Future<void> _share() async {
    final l10n = context.l10n;
    final base = AppConfig.instance.webAppUrl;
    await Clipboard.setData(
      ClipboardData(text: '$base${RouteNames.publicEvent(widget.eventId)}'),
    );
    if (mounted) showTopToast(context, l10n.publicEventLinkCopied);
  }

  Future<void> _report(PublicEvent event) => fileReport(
        context,
        ref,
        target: ReportTarget.event,
        id: event.id,
        title: context.l10n.publicEventReportTitle,
        reasons: publicEventReportReasons(context),
      );

  Future<void> _join() async {
    setState(() => _busy = true);
    final result =
        await ref.read(publicEventActionsProvider).join(widget.eventId);
    if (!mounted) return;
    // Joining puts this person in the chat; leaving takes them out.
    ref.invalidate(eventChatProvider(widget.eventId));
    setState(() => _busy = false);
    final error = result.error;
    if (error != null) {
      showTopToast(
        context,
        error.isEmpty ? context.l10n.publicEventFailed : error,
      );
    }
  }

  /// Still going after it turned private (true), or not (api#577).
  Future<void> _answer({required bool stay}) async {
    final l10n = context.l10n;
    setState(() => _busy = true);
    final error = await ref
        .read(publicEventActionsProvider)
        .answer(widget.eventId, stay: stay);
    if (!mounted) return;
    setState(() => _busy = false);
    if (error != null) {
      showTopToast(context, error.isEmpty ? l10n.publicEventFailed : error);
    } else if (!stay) {
      showTopToast(context, l10n.publicEventLeft);
    }
  }

  Future<void> _leave() async {
    final l10n = context.l10n;
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(
          l10n.publicEventLeaveTitle,
          style: AppTypography.display(size: 18),
        ),
        content: Text(l10n.publicEventLeaveBody, style: AppTypography.body()),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(
              l10n.publicEventKeep,
              style: AppTypography.display(size: 14),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              l10n.publicEventLeaveConfirm,
              style: AppTypography.display(
                size: 14,
                color: AppColors.error,
              ),
            ),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    setState(() => _busy = true);
    final error =
        await ref.read(publicEventActionsProvider).leave(widget.eventId);
    if (!mounted) return;
    setState(() => _busy = false);
    showTopToast(
      context,
      error == null
          ? l10n.publicEventLeft
          : (error.isEmpty ? l10n.publicEventFailed : error),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final event = ref.watch(publicEventProvider(widget.eventId));
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        actions: [
          if (event.hasValue && AppConfig.instance.webAppUrl.isNotEmpty)
            IconButton(
              key: const Key('public-event-share'),
              tooltip: l10n.publicEventShare,
              icon: const Icon(Icons.ios_share_rounded),
              onPressed: _share,
            ),
        ],
      ),
      body: SafeArea(
        child: event.when(
          // Keep the page while it refreshes after joining or leaving.
          skipLoadingOnRefresh: true,
          skipLoadingOnReload: true,
          loading: () => const DetailLoading(photoHeight: 200),
          error: (e, _) => e is ServerException && e.statusCode == 404
              ? AppStateView(
                  kind: AppStateKind.notFound,
                  title: l10n.publicEventGone,
                  actionLabel: l10n.publicEventSeeOthers,
                  onAction: () => context.pushReplacement(
                    RouteNames.publicEvents,
                  ),
                )
              : AppStateView(
                  kind: AppStateKind.error,
                  title: l10n.publicEventFailed,
                  actionLabel: l10n.retry,
                  onAction: () =>
                      ref.invalidate(publicEventProvider(widget.eventId)),
                ),
          data: (e) => _Details(
            event: e,
            busy: _busy,
            onJoin: _join,
            onLeave: _leave,
            onStay: () => _answer(stay: true),
            onGo: () => _answer(stay: false),
            onOthers: () => context.pushReplacement(RouteNames.publicEvents),
            onReport: () => unawaited(_report(e)),
          ),
        ),
      ),
    );
  }
}

class _Details extends StatelessWidget {
  const _Details({
    required this.event,
    required this.busy,
    required this.onJoin,
    required this.onLeave,
    required this.onStay,
    required this.onGo,
    required this.onOthers,
    required this.onReport,
  });

  final PublicEvent event;
  final bool busy;
  final VoidCallback onReport;
  final VoidCallback onJoin;
  final VoidCallback onLeave;
  final VoidCallback onStay;
  final VoidCallback onGo;
  final VoidCallback onOthers;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final date = DateFormat('EEE, d MMM yyyy, h:mm a', locale);
    final end = event.endAt;
    final when = end == null
        ? date.format(event.startAt)
        : '${date.format(event.startAt)} – '
            '${DateFormat('h:mm a', locale).format(end)}';
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              if (event.joined && event.askedToStay) ...[
                _StillGoing(busy: busy, onStay: onStay, onGo: onGo),
                const SizedBox(height: 16),
              ] else if (event.joined && !event.isPublic) ...[
                _Note(
                  text: event.stays ?? false
                      ? l10n.publicEventStaying
                      : l10n.publicEventNowPrivate,
                ),
                const SizedBox(height: 16),
              ],
              // The package's or venue's photo (mobile#577).
              if (event.photoUrl != null) ...[
                PhotoBox(
                  url: event.photoUrl,
                  width: double.infinity,
                  height: 200,
                  radius: 20,
                ),
                const SizedBox(height: 16),
              ],
              Text(event.name, style: AppTypography.display(size: 24)),
              if (event.hostFirstName != null) ...[
                const SizedBox(height: 16),
                _Host(name: event.hostFirstName!),
              ],
              const SizedBox(height: 16),
              _InfoCard(
                rows: [
                  _InfoRow(icon: Icons.calendar_today_outlined, text: when),
                  if (event.where != null || event.address != null)
                    _InfoRow(
                      icon: Icons.place_outlined,
                      text: event.joined && event.address != null
                          ? [event.placeName, event.address]
                              .whereType<String>()
                              .join(', ')
                          : event.where!,
                      hint: event.joined
                          ? null
                          : l10n.publicEventAddressAfterJoin,
                    ),
                  if (!event.joined)
                    _InfoRow(
                      icon: Icons.group_outlined,
                      text: event.isFull
                          ? l10n.publicEventFullNotice
                          : l10n.publicEventSpotsOpen(event.spotsLeft),
                      hint: event.isFull ? l10n.publicEventFullHint : null,
                    ),
                ],
              ),
              if (event.joined && event.ticketCode != null) ...[
                const SizedBox(height: 16),
                _Ticket(code: event.ticketCode!),
              ],
              if (event.joined) EventChatCard(bookingId: event.id),
              if (event.houseRules != null) ...[
                const SizedBox(height: 16),
                Text(
                  l10n.publicEventHouseRules,
                  style: AppTypography.display(),
                ),
                const SizedBox(height: 6),
                Text(event.houseRules!, style: AppTypography.body()),
              ],
              if (event.description.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(l10n.publicEventAbout, style: AppTypography.display()),
                const SizedBox(height: 6),
                Text(event.description, style: AppTypography.body()),
              ],
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  key: const Key('public-event-report'),
                  icon: const Icon(Icons.flag_outlined, size: 18),
                  label: Text(l10n.publicEventReport),
                  onPressed: onReport,
                ),
              ),
            ],
          ),
        ),
        _Footer(
          event: event,
          busy: busy,
          onJoin: onJoin,
          onLeave: onLeave,
          onOthers: onOthers,
        ),
      ],
    );
  }
}

/// Asked after the event turned private: keep the spot, or leave.
class _StillGoing extends StatelessWidget {
  const _StillGoing({
    required this.busy,
    required this.onStay,
    required this.onGo,
  });

  final bool busy;
  final VoidCallback onStay;
  final VoidCallback onGo;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.brCard,
        border: Border.all(color: AppColors.warning),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.publicEventStillGoingTitle,
            style: AppTypography.display(size: 18),
          ),
          const SizedBox(height: 6),
          Text(l10n.publicEventStillGoingBody, style: AppTypography.body()),
          const SizedBox(height: 16),
          PrimaryButton(
            label: l10n.publicEventKeepSpot,
            isLoading: busy,
            onPressed: busy ? null : onStay,
          ),
          const SizedBox(height: 8),
          SecondaryButton(
            label: l10n.publicEventLeaveEvent,
            onPressed: busy ? null : onGo,
          ),
        ],
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.brMd,
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.lock_outline,
            size: 18,
            color: AppColors.textSecondary,
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: AppTypography.body(size: 13))),
        ],
      ),
    );
  }
}

class _Host extends StatelessWidget {
  const _Host({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ExcludeSemantics(
          child: Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.surfaceRaised,
              shape: BoxShape.circle,
            ),
            child: Text(
              name.characters.first.toUpperCase(),
              style: AppTypography.display(size: 14),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.publicEventHostedBy,
              style: AppTypography.body(size: 12),
            ),
            Text(name, style: AppTypography.display(size: 15)),
          ],
        ),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.rows});

  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.brCard,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const SizedBox(height: 14),
            rows[i],
          ],
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text, this.hint});

  final IconData icon;
  final String text;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: AppColors.textSecondary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                text,
                style: AppTypography.body(color: AppColors.textPrimary),
              ),
              if (hint != null)
                Text(hint!, style: AppTypography.body(size: 12)),
            ],
          ),
        ),
      ],
    );
  }
}

/// The joined person's ticket: a QR the door scans and the code under it.
class _Ticket extends StatelessWidget {
  const _Ticket({required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.brCard,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          const Icon(Icons.check_circle, color: AppColors.success, size: 32),
          const SizedBox(height: 8),
          Text(
            l10n.publicEventGoingTitle,
            style: AppTypography.display(size: 20),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.publicEventGoingBody,
            textAlign: TextAlign.center,
            style: AppTypography.body(),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.lightSurface,
              borderRadius: AppRadius.brMd,
            ),
            child: QrImageView(
              data: code,
              size: 160,
              semanticsLabel: l10n.publicEventTicketCode(code),
            ),
          ),
          const SizedBox(height: 12),
          SelectableText(code, style: AppTypography.label()),
        ],
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({
    required this.event,
    required this.busy,
    required this.onJoin,
    required this.onLeave,
    required this.onOthers,
  });

  final PublicEvent event;
  final bool busy;
  final VoidCallback onJoin;
  final VoidCallback onLeave;
  final VoidCallback onOthers;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final Widget action;
    if (event.joined) {
      action = SecondaryButton(
        label: l10n.publicEventCantGo,
        isLoading: busy,
        onPressed: busy ? null : onLeave,
      );
    } else {
      action = Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  event.isFull ? l10n.publicEventFull : l10n.publicEventsFree,
                  style: AppTypography.display(),
                ),
                Text(
                  l10n.publicEventSpotsLeft(event.spotsLeft),
                  style: AppTypography.body(size: 13),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 180,
            child: event.isFull
                ? PrimaryButton(
                    label: l10n.publicEventSeeOthers,
                    onPressed: onOthers,
                  )
                : PrimaryButton(
                    label: l10n.publicEventJoin,
                    isLoading: busy,
                    onPressed: busy ? null : onJoin,
                  ),
          ),
        ],
      );
    }
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: action,
    );
  }
}
