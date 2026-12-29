import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/features/blocks/data/blocks_repository.dart';

/// The ids of the people I blocked, for features that hide what they post
/// (a group chat folds their messages away). Empty while the list loads or
/// if it fails, so nothing is hidden by mistake.
final Provider<Set<String>> blockedUserIdsProvider =
    Provider.autoDispose<Set<String>>(
  (ref) => {
    for (final b in ref.watch(blockedUsersProvider).value ?? <BlockedUser>[])
      b.id,
  },
);
