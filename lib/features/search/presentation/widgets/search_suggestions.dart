import 'package:flutter/material.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/search/data/search_suggestions.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// Recent and Recommended, shown while the search box is empty and focused.
class SearchSuggestions extends StatelessWidget {
  const SearchSuggestions({
    required this.recent,
    required this.recommended,
    required this.kindLabel,
    required this.onPick,
    super.key,
  });

  final List<SearchSuggestion> recent;
  final List<SearchSuggestion> recommended;
  final String Function(SearchSuggestion) kindLabel;
  final ValueChanged<SearchSuggestion> onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      children: [
        if (recent.isNotEmpty) ...[
          EyebrowLabel(l10n.searchRecent),
          for (final s in recent)
            _SuggestionRow(
              suggestion: s,
              subtitle: kindLabel(s),
              strong: false,
              onTap: () => onPick(s),
            ),
          const SizedBox(height: 14),
        ],
        EyebrowLabel(l10n.searchRecommended),
        for (final s in recommended)
          _SuggestionRow(
            suggestion: s,
            subtitle: s.reason ?? kindLabel(s),
            strong: true,
            onTap: () => onPick(s),
          ),
      ],
    );
  }
}

class _SuggestionRow extends StatelessWidget {
  const _SuggestionRow({
    required this.suggestion,
    required this.subtitle,
    required this.strong,
    required this.onTap,
  });

  final SearchSuggestion suggestion;
  final String subtitle;

  /// Recommended rows get a filled icon; recent ones a soft one.
  final bool strong;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 60),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: fox.line)),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: strong ? fox.primary : fox.primarySoft,
                shape: BoxShape.circle,
              ),
              child: Icon(
                strong ? Icons.auto_awesome_rounded : Icons.search_rounded,
                size: 20,
                color: strong ? fox.onPrimary : fox.primaryText,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    suggestion.query,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.display(size: 14, color: fox.ink),
                  ),
                  Text(
                    subtitle,
                    style: AppTypography.body(size: 12, color: fox.muted),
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
