import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/features/messages/data/messages_repository.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:go_router/go_router.dart';

/// Opens the chat with [userId]. Two citizens have no chat until a voice
/// request is accepted, so the server refuses and the Voice card opens
/// instead, where the request is sent or the existing chat opens. Any other
/// failure is thrown for the caller to show.
Future<void> openChatWithUser(
  BuildContext context,
  MessagesRepository repo,
  String userId,
) async {
  final String id;
  try {
    id = await repo.startWithUser(userId);
  } on UnauthorizedException catch (e) {
    if (e.code != 'VOICE_REQUEST_REQUIRED') rethrow;
    if (context.mounted) await context.push<void>(RouteNames.voiceCard(userId));
    return;
  }
  if (context.mounted) await context.push<void>(RouteNames.chat(id));
}
