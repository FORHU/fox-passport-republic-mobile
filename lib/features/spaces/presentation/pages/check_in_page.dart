import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/spaces/data/spaces_repository.dart';
import 'package:flutter_template/features/spaces/domain/space_models.dart';
import 'package:flutter_template/features/spaces/presentation/pages/ticket_scanner_page.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/space_top_actions.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/personal_code/personal_code_link.dart';
import 'package:flutter_template/shared/widgets/buttons.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/colors.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:go_router/go_router.dart';

/// Checks a citizen in by the personal QR in their own app (api#605). Event
/// Owners, their Organizers and Check-in Helpers, and a Venue's staff on the
/// day can do it; the server decides who may check in which event.
class CheckInPage extends ConsumerStatefulWidget {
  const CheckInPage({super.key});

  @override
  ConsumerState<CheckInPage> createState() => _CheckInPageState();
}

class _CheckInPageState extends ConsumerState<CheckInPage> {
  bool _checking = false;

  /// Opens the camera; a personal QR it reads is checked in straight away.
  Future<void> _scan() async {
    if (_checking) return;
    final scanned = await ref.read(ticketScannerProvider)(context);
    if (scanned == null || !mounted) return;
    final code = personalCodeFromScan(scanned);
    if (code == null) {
      showTopToast(context, context.l10n.checkInNotPersonal);
      return;
    }
    await _send(code);
  }

  /// Sends the scan, then follows what the server asks next: which event, or
  /// a declined guest's answer. [eventId] and [changeAnswer] are what that
  /// follow-up adds.
  Future<void> _send(
    String code, {
    String? eventId,
    bool changeAnswer = false,
  }) async {
    final l10n = context.l10n;
    setState(() => _checking = true);
    DoorScanResult? result;
    String? error;
    try {
      result = await ref.read(spacesRepositoryProvider).checkInPerson(
            code,
            eventId: eventId,
            changeAnswer: changeAnswer,
          );
    } on AppException catch (e) {
      error = e.message.isEmpty ? l10n.checkInFailed : e.message;
    } on Object {
      error = l10n.checkInFailed;
    }
    if (!mounted) return;
    setState(() => _checking = false);
    if (error != null) {
      showTopToast(context, error);
      return;
    }
    switch (result) {
      case DoorCheckedIn(:final name, :final eventName):
        showTopToast(
          context,
          eventName == null
              ? l10n.checkInDoneNamed(name)
              : l10n.checkInDoneAt(name, eventName),
        );
      case DoorChoose(:final name, :final choices):
        final picked = await _chooseEvent(name, choices);
        if (picked != null && mounted) {
          await _send(code, eventId: picked, changeAnswer: changeAnswer);
        }
      case DoorDeclined(:final name, :final eventId):
        final yes = await _askDeclined(name);
        if (yes && mounted) {
          await _send(code, eventId: eventId, changeAnswer: true);
        }
      case null:
        break;
    }
  }

  Future<String?> _chooseEvent(String name, List<DoorEventChoice> choices) {
    final l10n = context.l10n;
    return showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.canvas,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.checkInChooseTitle, style: AppTypography.body()),
              const SizedBox(height: 4),
              Text(
                l10n.checkInChooseBody(name),
                style: AppTypography.body(size: 13),
              ),
              const SizedBox(height: 8),
              for (final c in choices)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.event_rounded),
                  title: Text(c.eventName ?? ''),
                  onTap: () => Navigator.of(context).pop(c.eventId),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// A guest who declined is stopped at the entrance and asked again. True
  /// when they say yes.
  Future<bool> _askDeclined(String name) async {
    final l10n = context.l10n;
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.checkInDeclinedTitle(name)),
        content: Text(l10n.checkInDeclinedBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.checkInDeclinedNotNow),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.checkInDeclinedYes),
          ),
        ],
      ),
    );
    return yes ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: SpaceHeaderBar(title: l10n.checkInTitle),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Text(l10n.checkInIntro, style: AppTypography.body(size: 13)),
          const SizedBox(height: 20),
          PrimaryButton(
            label: l10n.checkInScan,
            icon: Icons.qr_code_scanner_rounded,
            isLoading: _checking,
            onPressed: _checking ? null : _scan,
          ),
          const SizedBox(height: 24),
          // Token perks bought for this event or venue are checked here too.
          SecondaryButton(
            label: l10n.perkScanTitle,
            icon: Icons.qr_code_2_rounded,
            onPressed: () => unawaited(context.push(RouteNames.perkScan)),
          ),
          const SizedBox(height: 8),
          SecondaryButton(
            label: l10n.perksYours,
            icon: Icons.redeem_outlined,
            onPressed: () => unawaited(context.push(RouteNames.perksOffered)),
          ),
        ],
      ),
    );
  }
}
