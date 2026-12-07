import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/public_agreements/public_agreement.dart';
import 'package:flutter_template/shared/public_agreements/public_agreements_repository.dart';
import 'package:flutter_template/shared/widgets/app_state_view.dart';
import 'package:flutter_template/shared/widgets/buttons.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/colors.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

String _when(BuildContext context, DateTime d) => DateFormat(
      'EEE, d MMM yyyy, h:mm a',
      Localizations.localeOf(context).toLanguageTag(),
    ).format(d);

/// Requests to make an event public that wait for this person's answer, as
/// the venue owner or the package's Event Foxer (screens 18, 25 and 28 of
/// the public-events design).
class PublicRequestsPage extends ConsumerWidget {
  const PublicRequestsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final requests = ref.watch(publicRequestsProvider);
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        centerTitle: false,
        title: Text(
          l10n.publicRequestsTitle,
          style: AppTypography.display(size: 20),
        ),
      ),
      body: SafeArea(
        child: requests.when(
          loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.accent),
          ),
          error: (_, __) => AppStateView(
            kind: AppStateKind.error,
            title: l10n.requestsLoadError,
            actionLabel: l10n.retry,
            onAction: () => ref.invalidate(publicRequestsProvider),
          ),
          data: (list) => list.isEmpty
              ? AppStateView(
                  kind: AppStateKind.empty,
                  icon: Icons.inbox_outlined,
                  title: l10n.publicRequestsEmpty,
                )
              : RefreshIndicator(
                  color: AppColors.accent,
                  onRefresh: () => ref.refresh(publicRequestsProvider.future),
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    itemCount: list.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, i) {
                      final r = list[i];
                      return Material(
                        color: AppColors.surface,
                        shape: RoundedRectangleBorder(
                          borderRadius: AppRadius.brCard,
                          side: const BorderSide(color: AppColors.border),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => unawaited(
                            context.push(RouteNames.publicRequest(r.id)),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(r.title, style: AppTypography.display()),
                                const SizedBox(height: 2),
                                Text(
                                  _when(context, r.startAt),
                                  style: AppTypography.body(size: 12),
                                ),
                                Text(
                                  l10n.requestsFrom(r.citizenFirstName),
                                  style: AppTypography.body(size: 12),
                                ),
                                if (r.deadlineAt != null)
                                  Text(
                                    l10n.requestsAnswerBy(
                                      _when(context, r.deadlineAt!),
                                    ),
                                    style: AppTypography.body(
                                      size: 12,
                                      color: AppColors.warning,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
        ),
      ),
    );
  }
}

/// One request: the event, the terms, and Agree, Change terms or Decline.
class PublicRequestPage extends ConsumerStatefulWidget {
  const PublicRequestPage({required this.requestId, super.key});

  final String requestId;

  @override
  ConsumerState<PublicRequestPage> createState() => _PublicRequestPageState();
}

class _PublicRequestPageState extends ConsumerState<PublicRequestPage> {
  bool _busy = false;

  Future<void> _done(String? error, String success) async {
    if (!mounted) return;
    setState(() => _busy = false);
    final l10n = context.l10n;
    if (error != null) {
      showTopToast(context, error.isEmpty ? l10n.requestsFailed : error);
      return;
    }
    showTopToast(context, success);
    if (context.canPop()) context.pop();
  }

  Future<void> _agree() async {
    final agreed = context.l10n.requestsAgreed;
    setState(() => _busy = true);
    final error =
        await ref.read(publicAgreementActionsProvider).agree(widget.requestId);
    await _done(error, agreed);
  }

  Future<void> _decline() async {
    final l10n = context.l10n;
    // null when dismissed; '' when declined without a reason.
    final reason = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceRaised,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => const _DeclineSheet(),
    );
    if (reason == null || !mounted) return;
    setState(() => _busy = true);
    final error = await ref
        .read(publicAgreementActionsProvider)
        .decline(widget.requestId, reason: reason);
    await _done(error, l10n.requestsDeclined);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final requests = ref.watch(publicRequestsProvider);
    final request =
        requests.value?.where((r) => r.id == widget.requestId).firstOrNull;
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(backgroundColor: AppColors.canvas),
      body: SafeArea(
        child: request == null
            ? requests.isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: AppColors.accent),
                  )
                : AppStateView(
                    kind: AppStateKind.notFound,
                    title: l10n.requestsGone,
                  )
            : Column(
                children: [
                  Expanded(child: _RequestDetails(request: request)),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: const BoxDecoration(
                      border: Border(top: BorderSide(color: AppColors.border)),
                    ),
                    child: Column(
                      children: [
                        PrimaryButton(
                          label: l10n.requestsAgree,
                          isLoading: _busy,
                          onPressed: _busy ? null : _agree,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: SecondaryButton(
                                label: l10n.requestsChangeTerms,
                                onPressed: _busy
                                    ? null
                                    : () => Navigator.of(context).push(
                                          MaterialPageRoute<void>(
                                            builder: (_) => ChangeTermsPage(
                                              request: request,
                                            ),
                                          ),
                                        ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: SecondaryButton(
                                label: l10n.requestsDecline,
                                onPressed:
                                    _busy ? null : () => unawaited(_decline()),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _RequestDetails extends StatelessWidget {
  const _RequestDetails({required this.request});

  final AgreementRequest request;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final r = request;
    final rows = <(String, String)>[
      (l10n.requestsBookedGuests, '${r.guestCount}'),
      (l10n.requestsOpenToPublic, l10n.requestsSpots(r.openSpots)),
      (l10n.requestsPriceToJoin, l10n.publicEventsFree),
    ];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          r.role == AgreementRole.eventFoxer
              ? l10n.requestsFoxerTitle(r.citizenFirstName)
              : l10n.requestsOwnerTitle(r.citizenFirstName),
          style: AppTypography.display(size: 24),
        ),
        const SizedBox(height: 8),
        Text(
          r.role == AgreementRole.eventFoxer
              ? l10n.requestsFoxerBody(r.citizenFirstName)
              : l10n.requestsOwnerBody(r.citizenFirstName),
          style: AppTypography.body(),
        ),
        if (r.deadlineAt != null)
          Text(
            l10n.requestsAnswerBy(_when(context, r.deadlineAt!)),
            style: AppTypography.body(color: AppColors.warning),
          ),
        const SizedBox(height: 16),
        _Box(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(r.title, style: AppTypography.display()),
              const SizedBox(height: 4),
              Text(_when(context, r.startAt), style: AppTypography.body()),
              if (r.venueName != null)
                Text(r.venueName!, style: AppTypography.body()),
              if (r.description != null) ...[
                const SizedBox(height: 4),
                Text(r.description!, style: AppTypography.body()),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        _Box(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Column(
            children: [
              for (var i = 0; i < rows.length; i++)
                Container(
                  constraints: const BoxConstraints(minHeight: 48),
                  decoration: BoxDecoration(
                    border: i == 0
                        ? null
                        : const Border(
                            top: BorderSide(color: AppColors.border),
                          ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(rows[i].$1, style: AppTypography.body()),
                      ),
                      Text(rows[i].$2, style: AppTypography.display(size: 14)),
                    ],
                  ),
                ),
            ],
          ),
        ),
        if (r.notes != null) ...[
          const SizedBox(height: 16),
          Text(l10n.publicEventHouseRules, style: AppTypography.display()),
          const SizedBox(height: 4),
          Text(r.notes!, style: AppTypography.body()),
        ],
      ],
    );
  }
}

/// Declining, with an optional reason the citizen sees. Pops the reason.
class _DeclineSheet extends StatefulWidget {
  const _DeclineSheet();

  @override
  State<_DeclineSheet> createState() => _DeclineSheetState();
}

class _DeclineSheetState extends State<_DeclineSheet> {
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.requestsDeclineTitle,
            style: AppTypography.display(size: 20),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _reason,
            maxLines: 3,
            inputFormatters: [LengthLimitingTextInputFormatter(300)],
            style: AppTypography.body(color: AppColors.textPrimary),
            decoration: InputDecoration(
              labelText: l10n.requestsDeclineReason,
              helperText: l10n.requestsDeclineHint,
            ),
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            label: l10n.requestsDecline,
            onPressed: () => Navigator.of(context).pop(_reason.text.trim()),
          ),
        ],
      ),
    );
  }
}

/// Changed terms for the citizen to accept: fewer open spots, house rules,
/// or both (screen 19).
class ChangeTermsPage extends ConsumerStatefulWidget {
  const ChangeTermsPage({required this.request, super.key});

  final AgreementRequest request;

  @override
  ConsumerState<ChangeTermsPage> createState() => _ChangeTermsPageState();
}

class _ChangeTermsPageState extends ConsumerState<ChangeTermsPage> {
  late int _spots = widget.request.openSpots;
  late final _rules = TextEditingController(text: widget.request.notes ?? '');
  bool _busy = false;

  @override
  void dispose() {
    _rules.dispose();
    super.dispose();
  }

  bool get _changed =>
      _spots != widget.request.openSpots ||
      (_rules.text.trim().isNotEmpty &&
          _rules.text.trim() != (widget.request.notes ?? ''));

  Future<void> _send() async {
    final l10n = context.l10n;
    final r = widget.request;
    setState(() => _busy = true);
    final rules = _rules.text.trim();
    final error = await ref.read(publicAgreementActionsProvider).counter(
          r.id,
          openSpots: _spots != r.openSpots ? _spots : null,
          notes: rules.isNotEmpty && rules != (r.notes ?? '') ? rules : null,
        );
    if (!mounted) return;
    setState(() => _busy = false);
    if (error != null) {
      showTopToast(context, error.isEmpty ? l10n.requestsFailed : error);
      return;
    }
    showTopToast(context, l10n.requestsTermsSent(r.citizenFirstName));
    Navigator.of(context)
      ..pop()
      ..maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final r = widget.request;
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        title: Text(
          l10n.requestsChangeTerms,
          style: AppTypography.display(size: 15),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    l10n.requestsYourTerms,
                    style: AppTypography.display(size: 24),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.requestsYourTermsBody(r.citizenFirstName),
                    style: AppTypography.body(),
                  ),
                  const SizedBox(height: 20),
                  _Box(
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.requestsMostSpots,
                                style: AppTypography.display(),
                              ),
                              Text(
                                l10n.requestsAskedFor(
                                  r.citizenFirstName,
                                  r.openSpots,
                                ),
                                style: AppTypography.body(size: 12),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: l10n.requestsFewerSpots,
                          onPressed: _spots > 1
                              ? () => setState(() => _spots--)
                              : null,
                          icon: const Icon(Icons.remove),
                        ),
                        SizedBox(
                          width: 32,
                          child: Text(
                            '$_spots',
                            textAlign: TextAlign.center,
                            style: AppTypography.display(size: 20),
                          ),
                        ),
                        IconButton(
                          tooltip: l10n.requestsMoreSpots,
                          onPressed: _spots < r.openSpots
                              ? () => setState(() => _spots++)
                              : null,
                          icon: const Icon(Icons.add),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _rules,
                    maxLines: 4,
                    onChanged: (_) => setState(() {}),
                    inputFormatters: [LengthLimitingTextInputFormatter(500)],
                    style: AppTypography.body(color: AppColors.textPrimary),
                    decoration: InputDecoration(
                      labelText: l10n.publicEventHouseRules,
                      helperText: l10n.requestsRulesHint,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: PrimaryButton(
                label: l10n.requestsSendTerms(r.citizenFirstName),
                isLoading: _busy,
                onPressed: _busy || !_changed ? null : _send,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Box extends StatelessWidget {
  const _Box({
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.brCard,
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }
}
