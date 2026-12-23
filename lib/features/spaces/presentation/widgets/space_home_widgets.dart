import 'package:flutter/material.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

// The building blocks of a space's home screen (the Venue Overview and the
// Event home): a heading, something that needs the person, an all-clear note
// and a thumb-sized shortcut.

/// A white card with the 1 px line border every space card uses.
BoxDecoration spaceCardDecoration(BuildContext context, {Color? border}) {
  final fox = context.fox;
  return BoxDecoration(
    color: fox.surface,
    borderRadius: AppRadius.brCard,
    border: Border.all(color: border ?? fox.line),
  );
}

/// What needs the person, as one card: a title, a line saying why, and one
/// main button. Used for the single most important thing on a space's home.
class NeedsYouCard extends StatelessWidget {
  const NeedsYouCard({
    required this.title,
    required this.text,
    required this.action,
    required this.onAction,
    this.count,
    super.key,
  });

  final String title;
  final String text;

  /// The label of the one main button.
  final String action;
  final VoidCallback onAction;

  /// Not drawn: the mockups put the number in the title. Kept so the Venue and
  /// Gear dashboards, which still pass it, compile until they drop it.
  final int? count;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: fox.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: fox.primarySoftBorder),
        boxShadow: [
          BoxShadow(
            color: fox.ink.withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.tourNeedsTitle.toUpperCase(),
            style: AppTypography.eyebrow(color: fox.primaryStrong),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: AppTypography.sectionTitle(color: fox.ink, size: 19),
          ),
          const SizedBox(height: 8),
          Text(text, style: AppTypography.body(size: 13, color: fox.muted)),
          const SizedBox(height: 12),
          FoxButton(label: action, expand: true, onPressed: onAction),
        ],
      ),
    );
  }
}

/// One thing that needs the person: what it is, and a tap to deal with it.
class AttentionRow extends StatelessWidget {
  const AttentionRow({
    required this.icon,
    required this.color,
    required this.text,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final Color color;
  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: fox.surface,
        borderRadius: AppRadius.brMd,
        child: InkWell(
          borderRadius: AppRadius.brMd,
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 52),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: AppRadius.brMd,
              border: Border.all(color: fox.line),
            ),
            child: Row(
              children: [
                Icon(icon, size: 22, color: color),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    text,
                    style: AppTypography.bodyText(color: fox.ink),
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: fox.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A plain row that opens somewhere, such as "3 bids waiting for your answer":
/// the words, and a chevron.
class LinkRow extends StatelessWidget {
  const LinkRow({required this.text, required this.onTap, super.key});

  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return Material(
      color: fox.surface,
      borderRadius: AppRadius.brCard,
      child: InkWell(
        borderRadius: AppRadius.brCard,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: spaceCardDecoration(context),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  text,
                  style: AppTypography.cardTitle(color: fox.ink),
                ),
              ),
              Icon(Icons.chevron_right_rounded, size: 18, color: fox.muted),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shown when nothing is waiting on the person.
class AllClearCard extends StatelessWidget {
  const AllClearCard({required this.text, super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: spaceCardDecoration(context),
      child: Row(
        children: [
          Icon(Icons.check_circle_rounded, color: fox.success),
          const SizedBox(width: 12),
          Expanded(
            child: Text(text, style: AppTypography.bodyText(color: fox.ink)),
          ),
        ],
      ),
    );
  }
}

class HomeSectionHeader extends StatelessWidget {
  const HomeSectionHeader({
    required this.title,
    this.action,
    this.onAction,
    super.key,
  });

  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title.toUpperCase(),
              style: AppTypography.eyebrow(color: fox.muted),
            ),
          ),
          if (action != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                foregroundColor: fox.primaryStrong,
                minimumSize: const Size(0, 44),
              ),
              child: Text(action!),
            ),
        ],
      ),
    );
  }
}

/// A large, thumb-sized shortcut: the icon over its name.
class QuickActionTile extends StatelessWidget {
  const QuickActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.badge,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  /// A count shown on the icon, such as how many are waiting.
  final int? badge;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return Material(
      color: fox.surface,
      borderRadius: AppRadius.brMd,
      child: InkWell(
        borderRadius: AppRadius.brMd,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 76),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: AppRadius.brMd,
            border: Border.all(color: fox.line),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Badge(
                isLabelVisible: (badge ?? 0) > 0,
                label: Text('${badge ?? 0}'),
                backgroundColor: fox.primaryStrong,
                textColor: fox.onPrimary,
                child: Icon(icon, size: 24, color: fox.primaryStrong),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.cardTitle(color: fox.ink, size: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A figure that opens the place where its detail is.
class KpiTile extends StatelessWidget {
  const KpiTile({
    required this.label,
    required this.value,
    required this.onTap,
    super.key,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return Material(
      color: fox.surface,
      borderRadius: AppRadius.brCard,
      child: InkWell(
        borderRadius: AppRadius.brCard,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 64),
          padding: const EdgeInsets.all(12),
          decoration: spaceCardDecoration(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.bigNumber(color: fox.ink, size: 22),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: AppTypography.body(size: 12, color: fox.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A row for something on a date: the weekday and day number in a tile, then
/// what it is and where, and an optional status chip. [today] outlines it.
class DateTileRow extends StatelessWidget {
  const DateTileRow({
    required this.weekday,
    required this.day,
    required this.title,
    required this.subtitle,
    this.status,
    this.today = false,
    this.onTap,
    super.key,
  });

  /// Already upper-cased and localised, such as "SAT" or "TODAY".
  final String weekday;
  final String day;
  final String title;
  final String subtitle;
  final Widget? status;
  final bool today;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return Material(
      color: fox.surface,
      borderRadius: AppRadius.brMd,
      child: InkWell(
        borderRadius: AppRadius.brMd,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 72),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: AppRadius.brMd,
            border: Border.all(color: today ? fox.primaryStrong : fox.line),
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                padding: const EdgeInsets.symmetric(vertical: 6),
                decoration: BoxDecoration(
                  color: fox.primarySoft,
                  borderRadius: AppRadius.brSm,
                ),
                child: Column(
                  children: [
                    Text(
                      weekday,
                      maxLines: 1,
                      style: AppTypography.eyebrow(color: fox.primaryText),
                    ),
                    Text(
                      day,
                      style: AppTypography.bigNumber(
                        color: fox.primaryText,
                        size: 22,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.cardTitle(color: fox.ink, size: 15),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.body(size: 12, color: fox.muted),
                    ),
                  ],
                ),
              ),
              if (status != null) ...[const SizedBox(width: 8), status!],
            ],
          ),
        ),
      ),
    );
  }
}
