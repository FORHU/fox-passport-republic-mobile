import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/spaces/data/active_space.dart';
import 'package:flutter_template/features/spaces/data/spaces_repository.dart';
import 'package:flutter_template/features/spaces/domain/listing_draft.dart';
import 'package:flutter_template/features/spaces/domain/provider_kind.dart';
import 'package:flutter_template/features/spaces/presentation/controllers/listing_studio_controller.dart';
import 'package:flutter_template/features/spaces/presentation/pages/listing_preview_page.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/listing_labels.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/studio_chrome.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/studio_fields.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/studio_media_step.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/catalog/provider_specialties.dart';
import 'package:flutter_template/shared/formatting/money.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// Adds a service or a piece of gear, or edits one the person already has,
/// in the steps every studio shares: Basics (what it is and where), Price,
/// Photos and video, and a Review where it is sent.
class ListingStudioPage extends ConsumerWidget {
  const ListingStudioPage({required this.kind, this.listingId, super.key});

  final ProviderKind kind;

  /// The listing to edit; null to add a new one.
  final String? listingId;

  ListingTarget get _target => (kind: kind, id: listingId);

  Future<void> _save(
    BuildContext context,
    WidgetRef ref, {
    required bool submit,
  }) async {
    final l10n = context.l10n;
    final before = ref.read(listingStudioProvider(_target));
    if (!submit && !before.draft.canSaveDraft) {
      showTopToast(context, l10n.listingDraftNeedsName);
      return;
    }
    final ok = await ref
        .read(listingStudioProvider(_target).notifier)
        .save(submit: submit);
    if (!context.mounted) return;
    if (!ok) {
      showTopToast(
        context,
        ref.read(listingStudioProvider(_target)).errorDetail ??
            l10n.studioSaveFailed,
      );
      return;
    }
    ref.invalidate(kind.isGear ? myAssetsProvider : myServicesProvider);
    showTopToast(
      context,
      before.live
          ? l10n.studioSavedChanges
          : submit
              ? l10n.studioSubmitted
              : l10n.studioSavedDraft,
    );
    final nav = Navigator.of(context);
    if (nav.canPop()) nav.pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final state = ref.watch(listingStudioProvider(_target));
    final controller = ref.read(listingStudioProvider(_target).notifier);
    final step = state.step;
    final labels = _missingLabels(l10n);
    final needs =
        state.showErrors ? state.missingIn(step, kind) : const <String>[];
    final ready = state.draft.isComplete(kind);

    return StudioScaffold(
      title: listingId != null
          ? l10n.listingTitleEdit
          : kind.isGear
              ? l10n.listingTitleNewGear
              : l10n.listingTitleNewService,
      steps: [for (final s in ListingStep.values) _stepLabel(l10n, s)],
      current: step.index,
      onSelectStep: (i) => controller.goTo(ListingStep.values[i]),
      loading: state.loading,
      loadFailed: state.loadFailed,
      onRetry: () => ref.invalidate(listingStudioProvider(_target)),
      dirty: state.dirty,
      saving: state.saving,
      live: state.live,
      // A live listing never goes back to draft: leaving keeps its changes.
      onSaveDraft: () => _save(context, ref, submit: state.live),
      onBack: controller.back,
      onNext: controller.next,
      actions: [
        FoxIconButton(
          key: const ValueKey('listing-preview'),
          icon: Icons.visibility_outlined,
          tooltip: l10n.listingPreview,
          // Pushed over the form, so going back finds it as it was. The
          // draft is read at the tap, not from the last build.
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => ListingPreviewPage(
                kind: kind,
                draft: ref.read(listingStudioProvider(_target)).draft,
              ),
            ),
          ),
        ),
      ],
      finalActions: StudioFinalActions(
        submitLabel: state.live ? l10n.studioSaveChanges : l10n.studioSubmit,
        onSubmit: ready ? () => _save(context, ref, submit: true) : null,
        saving: state.saving,
      ),
      children: [
        if (state.live) StudioNote(text: l10n.listingLiveNote),
        if (needs.isNotEmpty)
          StudioNeeds(items: [for (final key in needs) labels[key] ?? key]),
        ...switch (step) {
          ListingStep.basics => [
              _BasicsCard(kind: kind, state: state, controller: controller),
              _PlaceCard(kind: kind, state: state, controller: controller),
            ],
          ListingStep.price => [
              _PriceCard(kind: kind, state: state, controller: controller),
            ],
          ListingStep.media => [_MediaStep(state: state, target: _target)],
          ListingStep.review => [
              _ReviewStep(
                kind: kind,
                state: state,
                labels: labels,
                onGo: controller.goTo,
              ),
            ],
        },
      ],
    );
  }
}

String _stepLabel(AppLocalizations l10n, ListingStep step) => switch (step) {
      ListingStep.basics => l10n.studioStepBasics,
      ListingStep.price => l10n.studioStepPrice,
      ListingStep.media => l10n.studioStepMedia,
      ListingStep.review => l10n.studioStepReview,
    };

/// What each of [ListingDraft.missing]'s keys is called on screen.
Map<String, String> _missingLabels(AppLocalizations l10n) => {
      'category': l10n.listingCategory,
      'name': l10n.listingName,
      'description': l10n.studioMissingDescription,
      'place': l10n.listingMissingPlace,
      'price': l10n.studioMissingPrice,
      'photos': l10n.studioMissingPhotos,
    };

class _MediaStep extends ConsumerWidget {
  const _MediaStep({required this.state, required this.target});

  final ListingStudioState state;
  final ListingTarget target;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final controller = ref.read(listingStudioProvider(target).notifier);
    return StudioMediaStep(
      photos: state.draft.photos,
      pendingPhotos: [for (final p in state.pendingPhotos) p.bytes],
      photosBusy: state.uploading,
      onAddPhotos: () async {
        final chosen = await pickStudioPhotos(ref, controller.photoRoom);
        if (chosen.isNotEmpty) await controller.addPhotos(chosen);
      },
      onRemovePhoto: controller.removePhoto,
      photoError: state.error != 'photo'
          ? null
          : state.errorDetail == null
              ? l10n.studioPhotoFailed
              : l10n.studioPhotoFailedWhy(state.errorDetail!),
      video: state.draft.video,
      videoUploading: state.uploadingVideo,
      onAddVideo: () => pickStudioVideo(
        ref,
        onTooLarge: controller.videoTooLarge,
        onPicked: controller.addVideo,
      ),
      onRemoveVideo: controller.removeVideo,
      videoError: studioVideoError(l10n, state.videoError),
    );
  }
}

class _ReviewStep extends StatelessWidget {
  const _ReviewStep({
    required this.kind,
    required this.state,
    required this.labels,
    required this.onGo,
  });

  final ProviderKind kind;
  final ListingStudioState state;
  final Map<String, String> labels;
  final ValueChanged<ListingStep> onGo;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final d = state.draft;
    final place = [d.city, d.country].where((p) => p.trim().isNotEmpty);
    final price = d.price;
    final rate = listingRateLabel(l10n, d.billingRate);
    return StudioReview(
      title: d.name.trim().isEmpty
          ? (kind.isGear
              ? l10n.listingTitleNewGear
              : l10n.listingTitleNewService)
          : d.name.trim(),
      coverUrl: d.photos.isEmpty ? null : d.photos.first.url,
      hasVideo: d.video != null,
      lines: [
        if (price != null) '${formatMoney(price, d.currency)} · $rate',
        if (place.isNotEmpty) place.join(', '),
      ],
      missing: [
        for (final key in d.missing(kind))
          (label: labels[key] ?? key, onTap: () => onGo(state.stepOf(key))),
      ],
    );
  }
}

/// A field's name above a row of choices, as the boards draw "Type".
class _ChipChoice extends StatelessWidget {
  const _ChipChoice({
    required this.label,
    required this.value,
    required this.options,
    required this.labelOf,
    required this.onChanged,
    this.chipKey,
  });

  final String label;
  final String? value;
  final List<String> options;
  final String Function(String) labelOf;
  final ValueChanged<String> onChanged;

  /// Prefix for each chip's key, for tests.
  final String? chipKey;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTypography.display(size: 13, color: fox.ink)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final o in options)
                FoxChip(
                  key: chipKey == null ? null : ValueKey('$chipKey-$o'),
                  label: labelOf(o),
                  selected: o == value,
                  onTap: () => onChanged(o),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// "How many do you have?" with − and + either side of the number.
class _QuantityStepper extends StatelessWidget {
  const _QuantityStepper({required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.listingQuantity,
                  style: AppTypography.display(size: 13, color: fox.ink),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.listingQuantityHint,
                  style: AppTypography.body(size: 12, color: fox.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          FoxIconButton(
            key: const ValueKey('listing-quantity-less'),
            icon: Icons.remove_rounded,
            tooltip: l10n.listingQuantityLess,
            onPressed: value > 1 ? () => onChanged(value - 1) : null,
          ),
          SizedBox(
            width: 44,
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: AppTypography.display(size: 18, color: fox.ink).copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          FoxIconButton(
            key: const ValueKey('listing-quantity-more'),
            icon: Icons.add_rounded,
            tooltip: l10n.listingQuantityMore,
            onPressed: () => onChanged(value + 1),
          ),
        ],
      ),
    );
  }
}

class _BasicsCard extends ConsumerWidget {
  const _BasicsCard({
    required this.kind,
    required this.state,
    required this.controller,
  });

  final ProviderKind kind;
  final ListingStudioState state;
  final ListingStudioController controller;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final fox = context.fox;
    final d = state.draft;
    final roles = ref.watch(heldRolesProvider);
    // The catalog's subcategories for this kind, by main category (api#506).
    final catalog = ref.watch(providerSpecialtiesProvider).value;
    final names = <String, String>{
      for (final s in catalog ?? const <ProviderSpecialty>[]) s.slug: s.name,
    };
    final all = listingCategoryOptions(
      gear: kind.isGear,
      catalog: catalog,
      current: d.category,
    );
    // A service goes under the categories the person is approved for.
    final categories = kind.isGear
        ? all
        : [
            for (final c in all)
              if (c == d.category || roles.contains('providerFoxer')) c,
          ];
    return StudioCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StudioField(
            label: l10n.listingName,
            value: d.name,
            onChanged: (v) => controller.edit((x) => x.copyWith(name: v)),
          ),
          _ChipChoice(
            label: l10n.listingCategory,
            value: d.category,
            options: categories,
            chipKey: 'listing-category',
            labelOf: (c) => names[c] ?? listingCategoryLabel(l10n, c),
            onChanged: (v) => controller.edit((x) => x.copyWith(category: v)),
          ),
          StudioField(
            label: l10n.listingDescription,
            value: d.description,
            maxLines: 4,
            onChanged: (v) =>
                controller.edit((x) => x.copyWith(description: v)),
          ),
          if (!kind.isGear)
            // The card behind it has a colour, so the tile needs its own
            // Material to paint its splash on.
            Material(
              type: MaterialType.transparency,
              child: SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  l10n.listingTravel,
                  style: AppTypography.body(color: fox.ink),
                ),
                value: d.willingToTravel,
                activeThumbColor: fox.onPrimary,
                activeTrackColor: fox.success,
                onChanged: (v) =>
                    controller.edit((x) => x.copyWith(willingToTravel: v)),
              ),
            ),
        ],
      ),
    );
  }
}

class _PriceCard extends StatelessWidget {
  const _PriceCard({
    required this.kind,
    required this.state,
    required this.controller,
  });

  final ProviderKind kind;
  final ListingStudioState state;
  final ListingStudioController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final d = state.draft;
    // The board offers two ways to charge; a rate saved before (monthly,
    // say) stays offered so it is never lost by opening the form.
    final rates = [
      ...kind.isGear
          ? const ['hourly', 'daily', 'weekly']
          : const ['one_time', 'hourly'],
    ];
    if (!rates.contains(d.billingRate)) rates.add(d.billingRate);
    return StudioCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.listingBilling,
            style: AppTypography.display(size: 13, color: fox.ink),
          ),
          const SizedBox(height: 6),
          SegmentedControl(
            labels: [for (final r in rates) listingRateLabel(l10n, r)],
            selected: rates.indexOf(d.billingRate),
            onChanged: (i) =>
                controller.edit((x) => x.copyWith(billingRate: rates[i])),
          ),
          const SizedBox(height: 16),
          StudioField(
            label: l10n.listingPrice(d.currency),
            value: plainNumber(d.price),
            number: true,
            onChanged: (v) {
              final n = num.tryParse(v.trim());
              controller.edit(
                (x) => n == null
                    ? x.copyWith(clearPrice: true)
                    : x.copyWith(price: n),
              );
            },
          ),
          if (kind.isGear) ...[
            _QuantityStepper(
              value: d.quantity,
              onChanged: (n) => controller.edit((x) => x.copyWith(quantity: n)),
            ),
            _ChipChoice(
              label: l10n.listingCondition,
              value: d.condition,
              options: gearConditions,
              labelOf: (c) => listingConditionLabel(l10n, c),
              onChanged: (v) =>
                  controller.edit((x) => x.copyWith(condition: v)),
            ),
          ],
        ],
      ),
    );
  }
}

class _PlaceCard extends StatelessWidget {
  const _PlaceCard({
    required this.kind,
    required this.state,
    required this.controller,
  });

  final ProviderKind kind;
  final ListingStudioState state;
  final ListingStudioController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final d = state.draft;
    return StudioCard(
      title: l10n.listingWhere,
      hint: kind.isGear ? l10n.listingWhereGearHint : null,
      child: PlaceFields(
        country: d.country,
        state: d.state,
        city: d.city,
        countries: state.countries,
        states: state.states,
        cities: state.cities,
        locating: state.locating,
        locateProblem: state.locateProblem,
        onCountryText: (v) => controller.edit((x) => x.copyWith(country: v)),
        onStateText: (v) => controller.edit((x) => x.copyWith(state: v)),
        onCityText: controller.pickCity,
        onPickCountry: controller.pickCountry,
        onPickState: controller.pickState,
        onUseMyLocation: controller.useMyLocation,
      ),
    );
  }
}
