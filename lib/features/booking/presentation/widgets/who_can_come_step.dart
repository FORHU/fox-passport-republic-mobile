import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/shared/visibility/event_visibility.dart';
import 'package:flutter_template/theme/tokens/colors.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// "Who can come?": private, or public with what people would see.
class WhoCanComeStep extends StatefulWidget {
  const WhoCanComeStep({
    required this.visibility,
    required this.room,
    required this.listed,
    required this.onChanged,
    super.key,
  });

  final EventVisibility visibility;

  /// Booked guests who are not on the guest list: the most spots to open.
  final int room;

  /// How many are on the guest list.
  final int listed;
  final ValueChanged<EventVisibility> onChanged;

  @override
  State<WhoCanComeStep> createState() => _WhoCanComeStepState();
}

class _WhoCanComeStepState extends State<WhoCanComeStep> {
  late final _name = TextEditingController(text: widget.visibility.name);
  late final _about = TextEditingController(
    text: widget.visibility.description,
  );

  @override
  void dispose() {
    _name.dispose();
    _about.dispose();
    super.dispose();
  }

  EventVisibility get _v => widget.visibility;

  void _pick({required bool isPublic}) => widget.onChanged(
        _v.copyWith(
          isPublic: isPublic,
          // Every free place, the first time; then what was picked.
          openSpots: isPublic && _v.openSpots == 0 ? widget.room : _v.openSpots,
        ),
      );

  void _spots(int delta) => widget.onChanged(
        _v.copyWith(
          openSpots: (_v.openSpots + delta).clamp(1, math.max(1, widget.room)),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(l10n.whoTitle, style: AppTypography.display(size: 24)),
        const SizedBox(height: 16),
        _Option(
          key: const Key('who-private'),
          icon: Icons.lock_outline_rounded,
          title: l10n.whoPrivate,
          body: l10n.whoPrivateBody,
          selected: !_v.isPublic,
          onTap: () => _pick(isPublic: false),
        ),
        const SizedBox(height: 12),
        _Option(
          key: const Key('who-public'),
          icon: Icons.public_rounded,
          title: l10n.whoPublic,
          body: l10n.whoPublicBody,
          selected: _v.isPublic,
          onTap: () => _pick(isPublic: true),
        ),
        if (_v.isPublic) ...[
          const SizedBox(height: 24),
          TextField(
            key: const Key('who-name'),
            controller: _name,
            onChanged: (s) => widget.onChanged(_v.copyWith(name: s)),
            maxLength: EventVisibility.maxName,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: l10n.whoName,
              counterText: '',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('who-about'),
            controller: _about,
            onChanged: (s) => widget.onChanged(_v.copyWith(description: s)),
            minLines: 3,
            maxLines: 6,
            maxLength: EventVisibility.maxDescription,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: l10n.whoAbout,
              counterText: '',
            ),
          ),
          const SizedBox(height: 16),
          _Spots(
            value: _v.openSpots,
            room: widget.room,
            listed: widget.listed,
            onLess: _v.openSpots > 1 ? () => _spots(-1) : null,
            onMore: _v.openSpots < widget.room ? () => _spots(1) : null,
          ),
          if (_v.openSpots > widget.room || widget.room < 1) ...[
            const SizedBox(height: 8),
            Text(
              widget.room < 1
                  ? l10n.whoNoRoom
                  : l10n.whoTooManySpots(widget.room),
              style: AppTypography.body(size: 13, color: AppColors.warning),
            ),
          ],
        ],
      ],
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({
    required this.icon,
    required this.title,
    required this.body,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final String title;
  final String body;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      button: true,
      child: Material(
        color: AppColors.surface,
        borderRadius: AppRadius.brCard,
        child: InkWell(
          borderRadius: AppRadius.brCard,
          onTap: onTap,
          child: Container(
            padding: EdgeInsets.all(selected ? 16 : 17),
            decoration: BoxDecoration(
              borderRadius: AppRadius.brCard,
              border: Border.all(
                color:
                    selected ? AppColors.textPrimary : AppColors.borderStrong,
                width: selected ? 2 : 1,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: AppTypography.display()),
                      const SizedBox(height: 4),
                      Text(body, style: AppTypography.body()),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Icon(
                  selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_unchecked_rounded,
                  size: 22,
                  color:
                      selected ? AppColors.textPrimary : AppColors.inputBorder,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Spots extends StatelessWidget {
  const _Spots({
    required this.value,
    required this.room,
    required this.listed,
    required this.onLess,
    required this.onMore,
  });

  final int value;
  final int room;
  final int listed;
  final VoidCallback? onLess;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.brCard,
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.whoSpots, style: AppTypography.display()),
                Text(
                  listed == 0
                      ? l10n.whoSpotsUpTo(room)
                      : l10n.whoSpotsUpToListed(room, listed),
                  style: AppTypography.body(size: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            tooltip: l10n.whoFewerSpots,
            onPressed: onLess,
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            icon: const Icon(Icons.remove_rounded),
          ),
          Text('$value', style: AppTypography.display(size: 20)),
          IconButton(
            tooltip: l10n.whoMoreSpots,
            onPressed: onMore,
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
    );
  }
}
