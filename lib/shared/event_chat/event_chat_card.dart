import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/event_chat/event_chat_repository.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:go_router/go_router.dart';

/// "Open group chat", shown only to someone who is in the event's chat.
class EventChatCard extends ConsumerWidget {
  const EventChatCard({required this.bookingId, super.key});

  final String bookingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = ref.watch(eventChatProvider(bookingId)).asData?.value;
    if (id == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final fox = context.fox;
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: fox.surface,
        borderRadius: AppRadius.brCard,
        border: Border.all(color: fox.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.eventChatTitle, style: AppTypography.display()),
          const SizedBox(height: 4),
          Text(
            l10n.eventChatBody,
            style: AppTypography.body(size: 13, color: fox.muted),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: fox.primaryStrong,
              foregroundColor: fox.onPrimary,
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed: () => unawaited(context.push(RouteNames.chat(id))),
            icon: const Icon(Icons.mic_rounded, size: 20),
            label: Text(l10n.eventChatOpen),
          ),
        ],
      ),
    );
  }
}
