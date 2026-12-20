import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/invitation/data/invitation_repository.dart';
import 'package:flutter_template/features/invitation/domain/invitation.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/door_team/door_team.dart';
import 'package:flutter_template/shared/invited_events/invited_event.dart';
import 'package:flutter_template/shared/invited_events/invited_events_repository.dart';
import 'package:flutter_template/shared/navigation/return_after_sign_in.dart';
import 'package:flutter_template/shared/personal_code/personal_qr_box.dart';
import 'package:flutter_template/shared/widgets/app_state_view.dart';
import 'package:flutter_template/shared/widgets/buttons.dart';
import 'package:flutter_template/shared/widgets/network_image_box.dart'
    show decodeWidthFor;
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/colors.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

/// A guest's invitation (mobile#569), opened from the in-app notice or from
/// the email's link. The same ticket as the web page.
///
/// It asks the server each time it opens and again whenever the app comes
/// back to the foreground, so an answer given by email, on the web or in the
/// app is what shows (the one record is on the server).
///
/// [onAnswered] runs after an answer is sent, for what lives outside this
/// feature (the notification list marks the notice read).
///
/// Gestalt: one ticket on the dark canvas (figure/ground); the facts share
/// one region (common region); the stamp's ink says the answer (similarity).
class InvitationPage extends ConsumerStatefulWidget {
  const InvitationPage({required this.source, this.onAnswered, super.key});

  final InvitationSource source;
  final VoidCallback? onAnswered;

  @override
  ConsumerState<InvitationPage> createState() => _InvitationPageState();
}

class _InvitationPageState extends ConsumerState<InvitationPage>
    with WidgetsBindingObserver {
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Back from Gmail or the browser: the answer may have changed there.
    if (state == AppLifecycleState.resumed && !_sending) {
      ref.invalidate(invitationProvider(widget.source));
    }
  }

  Future<void> _answer({required bool accept}) async {
    if (_sending) return;
    setState(() => _sending = true);
    final l10n = context.l10n;
    try {
      await ref
          .read(invitationRepositoryProvider)
          .answer(widget.source, accept: accept);
      widget.onAnswered?.call();
      ref.invalidate(invitationProvider(widget.source));
    } on ServerException catch (e) {
      // A 429 says how long to wait; anything else gets the plain sentence.
      if (mounted) {
        showTopToast(
          context,
          e.statusCode == 429 ? e.message : l10n.invitationSendFailed,
        );
      }
    } on Exception {
      if (mounted) showTopToast(context, l10n.invitationSendFailed);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  /// Links a yes given earlier to this account, or asks the host when another
  /// email was invited. Says so when neither works.
  Future<void> _link() async {
    if (_sending) return;
    setState(() => _sending = true);
    final l10n = context.l10n;
    String message;
    try {
      final linked =
          await ref.read(invitationRepositoryProvider).link(widget.source);
      message = switch (linked) {
        AccountLink.linked => l10n.invitationLinked,
        AccountLink.pending => l10n.invitationAskedHost,
        _ => l10n.invitationLinkRefused,
      };
    } on ServerException catch (e) {
      message = switch (e.statusCode) {
        429 => e.message,
        409 || 404 => l10n.invitationLinkRefused,
        _ => l10n.invitationLinkFailed,
      };
    } on Exception {
      message = l10n.invitationLinkFailed;
    }
    if (!mounted) return;
    setState(() => _sending = false);
    ref.invalidate(invitationProvider(widget.source));
    showTopToast(context, message);
  }

  /// Opens [route] to sign in or up, and comes back to this invitation after.
  void _signInAt(String route) {
    final token = widget.source.token;
    if (token != null) {
      ref.read(returnAfterSignInProvider).path =
          '/invite/${Uri.encodeComponent(token)}';
    }
    context.go(route);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final invitation = ref.watch(invitationProvider(widget.source));
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(backgroundColor: AppColors.canvas),
      body: invitation.when(
        // Coming back to the app or pulling to refresh keeps the ticket on
        // screen while the latest answer loads. A change of account doesn't:
        // the address on it may not be for them.
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.accent),
        ),
        error: (error, _) => _failure(context, error),
        data: (data) => data.eventCancelled
            ? AppStateView(
                title: l10n.invitationCancelled,
              )
            : _content(context, data),
      ),
    );
  }

  Widget _failure(BuildContext context, Object error) {
    final l10n = context.l10n;
    final status = error is ServerException ? error.statusCode : null;
    if (status == 404) {
      return AppStateView(
        kind: AppStateKind.notFound,
        title: l10n.invitationNotFound,
      );
    }
    if (status == 409) {
      final started = AppStateView(title: l10n.invitationStarted);
      final body = error is ServerException ? error.body : null;
      final address = InvitationAddress.fromClosed(body);
      // While the event is on the API still says who runs the door: the guest
      // may be standing at it (api#802).
      final team = parseDoorTeam(body is Map ? body['doorTeam'] : null);
      final going = _goingNow();
      if (team.isEmpty && address == null && !going) return started;
      return ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          started,
          const SizedBox(height: 8),
          if (going) ...[const GuestQrPass(), const SizedBox(height: 20)],
          if (address != null) ...[
            _closedAddress(context, address),
            const SizedBox(height: 16),
          ],
          if (team.isNotEmpty) DoorTeamSection(team: team),
        ],
      );
    }
    return AppStateView(
      kind: AppStateKind.error,
      title: l10n.apiLoadFailed,
      actionLabel: l10n.retry,
      onAction: () => ref.invalidate(invitationProvider(widget.source)),
    );
  }

  /// The event is on, and a guest who had said yes may still need its address,
  /// or to link the account that shows it (api#840).
  Widget _closedAddress(BuildContext context, InvitationAddress address) {
    final l10n = context.l10n;
    final note = _addressNote(l10n, address);
    if (address.line == null && note == null) return const SizedBox.shrink();
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.brLg,
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.invitationWhere.toUpperCase(),
              style: AppTypography.label(),
            ),
            const SizedBox(height: 6),
            if (address.line case final line?) ...[
              Text(
                line,
                style: AppTypography.body(
                  size: 15,
                  color: AppColors.textPrimary,
                  weight: FontWeight.w600,
                ),
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: _MapsLink(query: line),
              ),
            ] else ...[
              Text(note!, style: AppTypography.body()),
              const SizedBox(height: 12),
              if (address.status == AddressStatus.signIn)
                PrimaryButton(
                  label: l10n.invitationSignInButton,
                  onPressed: () => _signInAt(RouteNames.login),
                )
              else if (address.status == AddressStatus.linkAccount)
                ..._linkButton(l10n, address.accountLink),
            ],
          ],
        ),
      ),
    );
  }

  /// Links, or asks the host. Nothing to press once the host was asked.
  List<Widget> _linkButton(AppLocalizations l10n, AccountLink? link) => [
        if (link != AccountLink.pending && link != AccountLink.declined)
          PrimaryButton(
            label: link == AccountLink.needsApproval
                ? l10n.invitationAskHost
                : l10n.invitationLinkButton,
            isLoading: _sending,
            onPressed: _sending ? null : () => unawaited(_link()),
          ),
      ];

  /// This account holds the invitation, so the door knows its QR. An API
  /// older than api#840 doesn't say, but only the guest opens it by id.
  bool _holds(bool signedIn, Invitation invitation) =>
      signedIn &&
      invitation.hasAccount &&
      switch (invitation.address.accountLink) {
        AccountLink.linked => true,
        null => widget.source.attendeeId != null,
        _ => false,
      };

  /// The event is on and its invitation closed, which is when the guest stands
  /// at the door: their list of invited events still knows they're going.
  bool _goingNow() {
    final id = widget.source.attendeeId;
    if (id == null) return false;
    final events =
        ref.watch(invitedEventsProvider(InvitedWhen.upcoming)).value?.items;
    return events?.any(
          (e) => e.attendeeId == id && e.showsQrAt(DateTime.now()),
        ) ??
        false;
  }

  /// Said yes, signed in, and no account holds the invitation yet.
  Widget _linkAccount(AppLocalizations l10n, AccountLink? link) => Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _linkNote(l10n, link) ?? l10n.invitationLinkBody,
              textAlign: TextAlign.center,
              style: AppTypography.body(),
            ),
            const SizedBox(height: 12),
            ..._linkButton(l10n, link),
          ],
        ),
      );

  Widget _content(BuildContext context, Invitation invitation) {
    final l10n = context.l10n;
    final host = invitation.hostFirstName;
    final answered = invitation.status != InvitationStatus.pending;
    final going = invitation.status == InvitationStatus.accepted;
    final signedIn = ref.watch(authControllerProvider).isAuthenticated;
    final linkable = going &&
        (invitation.address.status == AddressStatus.linkAccount ||
            (signedIn && !invitation.hasAccount));
    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(invitationProvider(widget.source));
        await ref.read(invitationProvider(widget.source).future);
      },
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Text(
            answered
                ? (going
                    ? l10n.invitationYoureGoing
                    : (host == null
                        ? l10n.invitationNotGoingTheHost
                        : l10n.invitationNotGoing(host)))
                : (host == null
                    ? l10n.invitationInvitedYou
                    : l10n.invitationInvitedBy(host)),
            textAlign: TextAlign.center,
            style: AppTypography.display(size: 26),
          ),
          if (going && host != null) ...[
            const SizedBox(height: 6),
            Text(
              l10n.invitationYoureGoingBody(host),
              textAlign: TextAlign.center,
              style: AppTypography.body(),
            ),
          ],
          const SizedBox(height: 20),
          _Ticket(
            invitation: invitation,
            onSignIn: () => _signInAt(RouteNames.login),
          ),
          const SizedBox(height: 20),
          if (linkable) _linkAccount(l10n, invitation.address.accountLink),
          if (going && _holds(signedIn, invitation)) ...[
            const GuestQrPass(),
            const SizedBox(height: 20),
          ],
          if (invitation.doorTeam.isNotEmpty) ...[
            DoorTeamSection(team: invitation.doorTeam),
            const SizedBox(height: 20),
          ],
          if (!answered) ...[
            PrimaryButton(
              label: l10n.invitationGoing,
              isLoading: _sending,
              onPressed:
                  _sending ? null : () => unawaited(_answer(accept: true)),
            ),
            const SizedBox(height: 4),
            TextButton(
              onPressed:
                  _sending ? null : () => unawaited(_answer(accept: false)),
              child: Text(
                l10n.invitationDecline,
                style: AppTypography.display(
                  size: 14,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ] else ...[
            Text(
              l10n.invitationChangedMind,
              textAlign: TextAlign.center,
              style: AppTypography.body(color: AppColors.textMuted),
            ),
            TextButton(
              onPressed:
                  _sending ? null : () => unawaited(_answer(accept: !going)),
              child: Text(
                going
                    ? l10n.invitationChangeToNotGoing
                    : l10n.invitationChangeToGoing,
                style: AppTypography.display(
                  size: 14,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            if (going) _signUp(context, invitation),
          ],
        ],
      ),
    );
  }

  /// A guest opening the link signed out, without an account yet: how to get
  /// their pass.
  Widget _signUp(BuildContext context, Invitation invitation) {
    final signedIn = ref.watch(authControllerProvider).isAuthenticated;
    final email = invitation.inviteEmail;
    if (signedIn || invitation.hasAccount || email == null) {
      return const SizedBox.shrink();
    }
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        children: [
          Text(
            l10n.invitationSignUp(email),
            textAlign: TextAlign.center,
            style: AppTypography.body(),
          ),
          const SizedBox(height: 12),
          PrimaryButton(
            label: l10n.invitationSignUpButton,
            onPressed: () => _signInAt(RouteNames.register),
          ),
        ],
      ),
    );
  }
}

/// The ticket: the event's photo or a band, its name, the facts, and the entry
/// stamp once answered (design A, as on the web page).
class _Ticket extends StatelessWidget {
  const _Ticket({required this.invitation, required this.onSignIn});

  final Invitation invitation;
  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final answered = invitation.status != InvitationStatus.pending;
    final going = invitation.status == InvitationStatus.accepted;
    final where =
        [invitation.placeName, invitation.city].whereType<String>().join(' · ');
    final address = invitation.address.line;
    final addressStatus = invitation.address.status;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        ClipRRect(
          borderRadius: AppRadius.brLg,
          child: DecoratedBox(
            decoration: const BoxDecoration(color: AppColors.surface),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _band(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        (going
                                ? l10n.invitationTagGoing
                                : l10n.invitationTagAdmit)
                            .toUpperCase(),
                        style: AppTypography.label(color: AppColors.accent),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        invitation.eventName,
                        style: AppTypography.display(size: 22),
                      ),
                    ],
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  child: Divider(color: AppColors.borderStrong, height: 1),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  child: Column(
                    children: [
                      _fact(
                        l10n.invitationDate,
                        DateFormat('EEE, MMM d, y').format(invitation.startAt),
                      ),
                      _fact(
                        l10n.invitationTime,
                        DateFormat.jm().format(invitation.startAt),
                      ),
                      if (where.isNotEmpty)
                        _fact(
                          l10n.invitationWhere,
                          address == null ? where : '$where\n$address',
                          note: _ticketNote(l10n, invitation.address),
                          action: address == null
                              ? (addressStatus == AddressStatus.signIn
                                  ? _FactLink(
                                      label: l10n.invitationSignInButton,
                                      onPressed: onSignIn,
                                    )
                                  : null)
                              : _MapsLink(
                                  query: [invitation.placeName, address]
                                      .whereType<String>()
                                      .join(', '),
                                ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        if (answered)
          Positioned(
            right: 12,
            top: 16,
            child: _EntryStamp(invitation: invitation),
          ),
      ],
    );
  }

  /// The event's photo, else a lime band naming its category. With the stamp
  /// on it, the category icon steps left so the stamp has the right side.
  Widget _band() {
    final photo = invitation.photoUrl;
    if (photo != null) {
      return Builder(
        builder: (context) => Image.network(
          photo,
          height: 144,
          width: double.infinity,
          fit: BoxFit.cover,
          cacheWidth: decodeWidthFor(
            width: MediaQuery.sizeOf(context).width,
            height: null,
            pixelRatio: MediaQuery.devicePixelRatioOf(context),
          ),
          errorBuilder: (_, __, ___) => _lime(),
        ),
      );
    }
    return _lime();
  }

  /// The lime band: the category's name and its icon. The icon sits on the
  /// left so the stamp has the band's right side.
  Widget _lime() => Container(
        height: 112,
        width: double.infinity,
        color: AppColors.accent,
        padding: const EdgeInsets.fromLTRB(16, 12, 0, 14),
        child: Stack(
          children: [
            Text(
              (invitation.category ?? 'event').toUpperCase(),
              style: AppTypography.label(color: AppColors.onAccent),
            ),
            Positioned(
              left: 4,
              bottom: 0,
              child: Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.onAccent, width: 2),
                ),
                child: Icon(
                  _categoryIcon(invitation.category),
                  size: 26,
                  color: AppColors.onAccent,
                ),
              ),
            ),
          ],
        ),
      );

  static IconData _categoryIcon(String? category) => switch (category) {
        'corporate' => Icons.business_center_outlined,
        'birthday' => Icons.cake_outlined,
        'wedding' => Icons.favorite_border,
        'social' => Icons.celebration_outlined,
        _ => Icons.event_outlined,
      };

  Widget _fact(
    String label,
    String value, {
    String? note,
    Widget? action,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 70,
            child: Text(
              label.toUpperCase(),
              style: AppTypography.label(),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: AppTypography.body(
                    size: 15,
                    color: AppColors.textPrimary,
                    weight: FontWeight.w600,
                  ),
                ),
                if (note != null)
                  Text(
                    note,
                    style: AppTypography.body(
                      size: 12,
                      color: AppColors.textMuted,
                    ),
                  ),
                if (action != null) action,
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// What stands between the guest and the address, in words.
String? _addressNote(AppLocalizations l10n, InvitationAddress address) =>
    switch (address.status) {
      AddressStatus.accept => l10n.invitationAddressAfterYes,
      AddressStatus.signIn => l10n.invitationAddressSignIn,
      AddressStatus.linkAccount => switch (
            _linkNote(l10n, address.accountLink)) {
          final note? => l10n.invitationAddressPrivate(note),
          null => l10n.invitationAddressLink,
        },
      AddressStatus.visible || AddressStatus.unavailable => null,
    };

/// The ticket's note. When the host has to approve, the panel under the ticket
/// explains it, so the ticket doesn't say it a second time.
String? _ticketNote(AppLocalizations l10n, InvitationAddress address) =>
    address.status == AddressStatus.linkAccount &&
            _linkNote(l10n, address.accountLink) != null
        ? l10n.invitationAddressIsPrivate
        : _addressNote(l10n, address);

/// Why this account has to wait for the host. Null when it can just link.
String? _linkNote(AppLocalizations l10n, AccountLink? link) => switch (link) {
      AccountLink.needsApproval => l10n.invitationNeedsApproval,
      AccountLink.pending => l10n.invitationPendingApproval,
      AccountLink.declined => l10n.invitationApprovalDeclined,
      AccountLink.linked || AccountLink.available || null => null,
    };

class _MapsLink extends StatelessWidget {
  const _MapsLink({required this.query});

  final String query;

  @override
  Widget build(BuildContext context) {
    return _FactLink(
      label: context.l10n.invitationOpenMaps,
      onPressed: () => unawaited(
        launchUrl(
          Uri.https('www.google.com', '/maps/search/', {
            'api': '1',
            'query': query,
          }),
          mode: LaunchMode.externalApplication,
        ),
      ),
    );
  }
}

/// A small action under a fact, such as the map or sign-in.
class _FactLink extends StatelessWidget {
  const _FactLink({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      style: TextButton.styleFrom(
        padding: EdgeInsets.zero,
        minimumSize: const Size(0, 32),
        alignment: Alignment.centerLeft,
      ),
      onPressed: onPressed,
      child: Text(
        label,
        style: AppTypography.display(size: 13, color: AppColors.accent),
      ),
    );
  }
}

/// The ink stamp a border officer puts in a passport: a dark box with a
/// double border, FoxPassport on top, the answer, and the day. Lime ink for a
/// yes, grey for a no.
class _EntryStamp extends StatelessWidget {
  const _EntryStamp({required this.invitation});

  final Invitation invitation;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final going = invitation.status == InvitationStatus.accepted;
    final ink = going ? AppColors.accent : AppColors.textSecondary;
    final day = DateFormat('d MMM').format(invitation.startAt).toUpperCase();
    final line =
        '${going ? l10n.invitationStampEntry : l10n.invitationStampDeclined}'
                ' · $day'
            .toUpperCase();
    return Semantics(
      label: going ? l10n.invitationStampGoing : l10n.invitationStampNotGoing,
      child: Transform.rotate(
        angle: -0.1,
        child: Container(
          width: 118,
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
          decoration: BoxDecoration(
            color: AppColors.canvas,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: ink, width: 2.5),
            boxShadow: const [
              BoxShadow(
                color: AppColors.shadow,
                blurRadius: 14,
                offset: Offset(0, 6),
              ),
            ],
          ),
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.canvas, width: 2.5),
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(5),
              border: Border.all(color: ink, width: 1.5),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(4, 6, 4, 4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'FOXPASSPORT',
                    style: AppTypography.label(color: ink).copyWith(
                      fontSize: 8,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.pets_rounded, size: 18, color: ink),
                      const SizedBox(width: 5),
                      // A word is never cut in two: "GOING" shrinks to fit
                      // the box on one line, "NOT GOING" breaks between words.
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            (going
                                    ? l10n.invitationStampGoing
                                    : l10n.invitationStampNotGoing)
                                .toUpperCase(),
                            textAlign: TextAlign.center,
                            softWrap: !going,
                            maxLines: going ? 1 : 2,
                            style: AppTypography.hero(
                              size: going ? 19 : 13,
                              color: ink,
                            ).copyWith(height: 1.05),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  // One line: it shrinks to fit rather than wrap.
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      line,
                      maxLines: 1,
                      softWrap: false,
                      style: AppTypography.label(color: ink).copyWith(
                        fontSize: 7,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
