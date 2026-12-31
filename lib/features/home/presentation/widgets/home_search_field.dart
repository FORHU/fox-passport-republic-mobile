import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/home/presentation/controllers/home_filter.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// Home's search (mobile#748): the words narrow the reels below, in place.
/// It waits for a pause in typing so each key does not reload the grid.
class HomeSearchField extends ConsumerStatefulWidget {
  const HomeSearchField({super.key});

  /// How long typing pauses before the reels follow.
  static const debounce = Duration(milliseconds: 400);

  @override
  ConsumerState<HomeSearchField> createState() => _HomeSearchFieldState();
}

class _HomeSearchFieldState extends ConsumerState<HomeSearchField> {
  late final _controller = TextEditingController(
    text: ref.read(homeSearchProvider),
  );
  Timer? _wait;

  @override
  void dispose() {
    _wait?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _apply(String words) {
    _wait?.cancel();
    ref.read(homeSearchProvider.notifier).set(words);
  }

  void _changed(String words) {
    setState(() {}); // Shows or hides the clear button.
    _wait?.cancel();
    _wait = Timer(HomeSearchField.debounce, () => _apply(words));
  }

  void _clear() {
    _controller.clear();
    setState(() {});
    _apply('');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    return TextField(
      key: const Key('home-search'),
      controller: _controller,
      textInputAction: TextInputAction.search,
      onChanged: _changed,
      onSubmitted: _apply,
      style: AppTypography.body(color: fox.ink),
      decoration: InputDecoration(
        filled: true,
        fillColor: fox.surface,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(999),
          borderSide: BorderSide(color: fox.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(999),
          borderSide: BorderSide(color: fox.primaryStrong),
        ),
        prefixIcon: Icon(Icons.search_rounded, color: fox.muted),
        hintText: l10n.homeSearchHint,
        suffixIcon: _controller.text.isEmpty
            ? null
            : IconButton(
                tooltip: l10n.homeSearchClear,
                onPressed: _clear,
                icon: Icon(Icons.close_rounded, color: fox.muted),
              ),
      ),
    );
  }
}
