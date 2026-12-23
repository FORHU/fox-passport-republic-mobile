import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/spaces/data/spaces_repository.dart';
import 'package:flutter_template/features/spaces/domain/venue_draft.dart';
import 'package:flutter_template/features/spaces/presentation/controllers/venue_studio_controller.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/coverage_area_choice.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/service_area_map.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/studio_chrome.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/studio_fields.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/studio_media_step.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/currency/currency.dart';
import 'package:flutter_template/shared/formatting/money.dart';
import 'package:flutter_template/shared/policies/cancellation_terms.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/colors.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:go_router/go_router.dart';

/// Creates a venue, or edits one the person already has, in steps: basics,
/// location, photos and video, what it offers and costs, availability and a
/// final review.
class VenueStudioPage extends ConsumerWidget {
  const VenueStudioPage({this.venueId, super.key});

  /// The venue to edit; null to add a new one.
  final String? venueId;

  Future<void> _save(
    BuildContext context,
    WidgetRef ref, {
    required bool submit,
  }) async {
    final l10n = context.l10n;
    final controller = ref.read(venueStudioProvider(venueId).notifier);
    final live = ref.read(venueStudioProvider(venueId)).live;
    final ok = await controller.save(submit: submit);
    if (!context.mounted) return;
    if (!ok) {
      final error = ref.read(venueStudioProvider(venueId)).error;
      showTopToast(
        context,
        error == 'overlap' ? l10n.studioOverlapRefused : l10n.studioSaveFailed,
      );
      return;
    }
    ref.invalidate(myVenuesProvider);
    showTopToast(
      context,
      live
          ? l10n.studioSavedChanges
          : submit
              ? l10n.studioSubmitted
              : l10n.studioSavedDraft,
    );
    if (context.canPop()) context.pop();
  }

  /// Saves what is there as a draft from any step (mobile#501), or a live
  /// venue's changes. A draft needs its name, as the API does.
  Future<void> _saveDraft(BuildContext context, WidgetRef ref) async {
    final state = ref.read(venueStudioProvider(venueId));
    if (state.live) return _save(context, ref, submit: true);
    if (!state.canSaveDraft) {
      showTopToast(context, context.l10n.studioDraftNeedsName);
      ref.read(venueStudioProvider(venueId).notifier).goTo(StudioStep.basics);
      return;
    }
    await _save(context, ref, submit: false);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final state = ref.watch(venueStudioProvider(venueId));
    final controller = ref.read(venueStudioProvider(venueId).notifier);
    final step = state.step;
    final needs = state.showErrors ? state.missingIn(step) : const <String>[];

    return StudioScaffold(
      title: venueId == null ? l10n.studioTitleNew : l10n.studioTitleEdit,
      steps: [for (final s in StudioStep.values) _stepLabel(l10n, s)],
      current: step.index,
      onSelectStep: (i) => controller.goTo(StudioStep.values[i]),
      loading: state.loading,
      loadFailed: state.loadFailed,
      onRetry: () => ref.invalidate(venueStudioProvider(venueId)),
      dirty: state.dirty,
      saving: state.saving,
      live: state.live,
      onSaveDraft: () => _saveDraft(context, ref),
      onBack: controller.back,
      onNext: controller.next,
      finalActions: StudioFinalActions(
        submitLabel: state.live ? l10n.studioSaveChanges : l10n.studioSubmit,
        // A live venue only ever keeps its changes; it never goes back to
        // draft.
        onSubmit:
            state.canSubmit ? () => _save(context, ref, submit: true) : null,
        onBack: controller.back,
        onDraft: state.live ? null : () => _save(context, ref, submit: false),
        saving: state.saving,
      ),
      children: [
        if (state.live) StudioNote(text: l10n.studioLiveNote),
        if (needs.isNotEmpty)
          StudioNeeds(
            items: [for (final key in needs) _missingLabels(l10n)[key] ?? key],
          ),
        switch (step) {
          StudioStep.basics => StudioCard(
              child: _BasicsStep(state: state, ref: ref, id: venueId),
            ),
          StudioStep.location =>
            _LocationStep(state: state, ref: ref, id: venueId),
          StudioStep.media => _MediaStep(state: state, id: venueId),
          StudioStep.offer => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StudioCard(
                  child: _PricingStep(state: state, ref: ref, id: venueId),
                ),
                _DetailsStep(state: state, ref: ref, id: venueId),
              ],
            ),
          StudioStep.availability => StudioCard(
              child: _AvailabilityStep(state: state, ref: ref, id: venueId),
            ),
          StudioStep.review => _ReviewStep(
              state: state,
              onGo: controller.goTo,
            ),
        },
      ],
    );
  }
}

String _stepLabel(AppLocalizations l10n, StudioStep step) => switch (step) {
      StudioStep.basics => l10n.studioStepBasics,
      StudioStep.location => l10n.studioStepLocation,
      StudioStep.media => l10n.studioStepMedia,
      StudioStep.offer => l10n.studioStepOffer,
      StudioStep.availability => l10n.studioStepAvailability,
      StudioStep.review => l10n.studioStepReview,
    };

/// What each key of `VenueDraft.missing` is called to the host.
Map<String, String> _missingLabels(AppLocalizations l10n) => {
      'name': l10n.studioMissingName,
      'category': l10n.studioMissingCategory,
      'description': l10n.studioMissingDescription,
      'capacity': l10n.studioMissingCapacity,
      'address': l10n.studioMissingAddress,
      'district': l10n.studioMissingDistrict,
      'location': l10n.studioMissingLocation,
      'photos': l10n.studioMissingPhotos,
      'price': l10n.studioMissingPrice,
    };

// -- Steps ------------------------------------------------------------------

class _BasicsStep extends StatelessWidget {
  const _BasicsStep({required this.state, required this.ref, required this.id});

  final VenueStudioState state;
  final WidgetRef ref;
  final String? id;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final d = state.draft;
    final edit = ref.read(venueStudioProvider(id).notifier).edit;
    final missing = state.showErrors
        ? state.missingIn(StudioStep.basics)
        : const <String>[];
    String? errorFor(String key) =>
        missing.contains(key) ? l10n.studioRequiredField : null;
    final categories = {
      'indoor': l10n.studioCategoryIndoor,
      'outdoor': l10n.studioCategoryOutdoor,
      'hotel': l10n.studioCategoryHotel,
      'beach_resort': l10n.studioCategoryBeachResort,
      'garden': l10n.studioCategoryGarden,
      'mix': l10n.studioCategoryMix,
      'other': l10n.studioCategoryOther,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StudioField(
          label: l10n.studioName,
          required: true,
          errorText: errorFor('name'),
          value: d.name,
          onChanged: (v) => edit((x) => x.copyWith(name: v)),
        ),
        StudioField(
          label: l10n.studioDescription,
          required: true,
          errorText: errorFor('description'),
          value: d.description,
          maxLines: 4,
          onChanged: (v) => edit((x) => x.copyWith(description: v)),
        ),
        StudioField(
          label: l10n.studioCapacity,
          required: true,
          errorText: errorFor('capacity'),
          value: d.capacity?.toString() ?? '',
          number: true,
          onChanged: (v) {
            final n = int.tryParse(v);
            edit(
              (x) => n == null
                  ? x.copyWith(clearCapacity: true)
                  : x.copyWith(capacity: n),
            );
          },
        ),
        const SizedBox(height: 8),
        Text('${l10n.studioCategory} *', style: AppTypography.label()),
        if (errorFor('category') != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              errorFor('category')!,
              style: AppTypography.body(size: 12, color: AppColors.error),
            ),
          ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final entry in categories.entries)
              ChoiceChip(
                label: Text(entry.value),
                selected: d.category == entry.key,
                onSelected: (_) => edit((x) => x.copyWith(category: entry.key)),
              ),
          ],
        ),
      ],
    );
  }
}

class _LocationStep extends StatelessWidget {
  const _LocationStep({
    required this.state,
    required this.ref,
    required this.id,
  });

  final VenueStudioState state;
  final WidgetRef ref;
  final String? id;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final d = state.draft;
    final studio = ref.read(venueStudioProvider(id).notifier);
    final edit = studio.edit;
    final overlapping = state.overlapping;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StudioCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StudioField(
                label: l10n.studioAddress,
                required: true,
                errorText: state.showErrors && d.address.trim().isEmpty
                    ? l10n.studioRequiredField
                    : null,
                value: d.address,
                onChanged: (v) => edit((x) => x.copyWith(address: v)),
              ),
              PlaceFields(
                country: d.country,
                state: d.state,
                city: d.city,
                countries: state.countries,
                states: state.states,
                cities: state.cities,
                district: d.district,
                districts: state.districts,
                onDistrict: studio.pickDistrict,
                locating: state.locating,
                locateProblem: state.locateProblem,
                onCountryText: (v) => edit((x) => x.copyWith(country: v)),
                onStateText: (v) => edit((x) => x.copyWith(state: v)),
                onCityText: studio.pickCity,
                onPickCountry: studio.pickCountry,
                onPickState: studio.pickState,
                onUseMyLocation: studio.useMyLocation,
              ),
            ],
          ),
        ),
        StudioCard(
          title: l10n.studioServiceArea,
          hint: l10n.studioServiceAreaHint,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ServiceAreaMap(
                center: d.center,
                neighbours: state.neighbours,
                onPin: (p) => edit((x) => x.copyWith(center: p)),
              ),
              const SizedBox(height: 16),
              // How far it serves, in place of a drawn radius (mobile#498).
              CoverageAreaChoice(
                value: d.coverageArea,
                onChanged: (v) => edit((x) => x.copyWith(coverageArea: v)),
              ),
              const SizedBox(height: 8),
              if (d.center == null)
                Text(
                  l10n.studioNoPin,
                  style:
                      AppTypography.body(size: 13, color: AppColors.textMuted),
                ),
              if (overlapping.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    l10n.studioOverlap(overlapping.join(', ')),
                    style:
                        AppTypography.body(size: 13, color: AppColors.warning),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Photos and the video, through the media step every studio shares.
class _MediaStep extends ConsumerWidget {
  const _MediaStep({required this.state, required this.id});

  final VenueStudioState state;
  final String? id;

  String? _photoError(AppLocalizations l10n) {
    if (state.error != 'photo') return null;
    final why = state.errorDetail;
    if (state.failedPhotos > 1) {
      return why == null
          ? l10n.studioPhotosFailed(state.failedPhotos)
          : l10n.studioPhotosFailedWhy(state.failedPhotos, why);
    }
    return why == null
        ? l10n.studioPhotoFailed
        : l10n.studioPhotoFailedWhy(why);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final controller = ref.read(venueStudioProvider(id).notifier);
    return StudioMediaStep(
      photos: state.draft.photos,
      pendingPhotos: [for (final p in state.pendingPhotos) p.bytes],
      photosBusy: state.uploading,
      onAddPhotos: () async {
        final chosen = await pickStudioPhotos(ref, controller.photoRoom);
        if (chosen.isNotEmpty) await controller.addPhotos(chosen);
      },
      onRemovePhoto: controller.removePhoto,
      photoError: _photoError(l10n),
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

/// What a venue can offer. Hosts pick from these or add their own, which is
/// what the web does with its resource palette.
const _presets = <String, List<String>>{
  'spaceType': ['Main hall', 'Garden', 'Rooftop', 'Poolside', 'Function room'],
  'amenities': ['Wi-Fi', 'Parking', 'Air conditioning', 'Restrooms', 'Kitchen'],
  'techAv': ['Sound system', 'Projector', 'Microphones', 'Stage lighting'],
  'staffing': ['Security', 'Ushers', 'Cleaning crew'],
  'policies': ['No smoking', 'No outside alcohol', 'Quiet after 10pm'],
};

class _DetailsStep extends StatelessWidget {
  const _DetailsStep({
    required this.state,
    required this.ref,
    required this.id,
  });

  final VenueStudioState state;
  final WidgetRef ref;
  final String? id;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final d = state.draft;
    final edit = ref.read(venueStudioProvider(id).notifier).edit;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Group(
          title: l10n.studioSpaceType,
          presets: _presets['spaceType']!,
          chosen: d.spaceType,
          onChanged: (v) => edit((x) => x.copyWith(spaceType: v)),
        ),
        _Group(
          title: l10n.studioAmenities,
          presets: _presets['amenities']!,
          chosen: d.amenities,
          onChanged: (v) => edit((x) => x.copyWith(amenities: v)),
        ),
        _Group(
          title: l10n.studioTechAv,
          presets: _presets['techAv']!,
          chosen: d.techAv,
          onChanged: (v) => edit((x) => x.copyWith(techAv: v)),
        ),
        _Group(
          title: l10n.studioStaffing,
          presets: _presets['staffing']!,
          chosen: d.staffing,
          onChanged: (v) => edit((x) => x.copyWith(staffing: v)),
        ),
        _Group(
          title: l10n.studioPolicies,
          presets: _presets['policies']!,
          chosen: d.policies,
          onChanged: (v) => edit((x) => x.copyWith(policies: v)),
        ),
      ],
    );
  }
}

class _Group extends StatefulWidget {
  const _Group({
    required this.title,
    required this.presets,
    required this.chosen,
    required this.onChanged,
  });

  final String title;
  final List<String> presets;
  final List<String> chosen;
  final ValueChanged<List<String>> onChanged;

  @override
  State<_Group> createState() => _GroupState();
}

class _GroupState extends State<_Group> {
  final _custom = TextEditingController();

  @override
  void dispose() {
    _custom.dispose();
    super.dispose();
  }

  void _toggle(String item) {
    final has = widget.chosen.contains(item);
    widget.onChanged([
      for (final c in widget.chosen)
        if (c != item) c,
      if (!has) item,
    ]);
  }

  void _addCustom() {
    final text = _custom.text.trim();
    if (text.isEmpty) return;
    _custom.clear();
    if (!widget.chosen.contains(text)) {
      widget.onChanged([...widget.chosen, text]);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // Presets first, then anything the host typed (or the web saved).
    final items = [
      ...widget.presets,
      for (final c in widget.chosen)
        if (!widget.presets.contains(c)) c,
    ];
    return StudioCard(
      title: widget.title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final item in items)
                FilterChip(
                  label: Text(item),
                  selected: widget.chosen.contains(item),
                  onSelected: (_) => _toggle(item),
                ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _custom,
            decoration: InputDecoration(
              hintText: l10n.studioAddCustom,
              suffixIcon: IconButton(
                tooltip: l10n.studioAddCustom,
                onPressed: _addCustom,
                icon: const Icon(Icons.add_rounded),
              ),
            ),
            onSubmitted: (_) => _addCustom(),
          ),
        ],
      ),
    );
  }
}

class _PricingStep extends StatelessWidget {
  const _PricingStep({
    required this.state,
    required this.ref,
    required this.id,
  });

  final VenueStudioState state;
  final WidgetRef ref;
  final String? id;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final d = state.draft;
    final edit = ref.read(venueStudioProvider(id).notifier).edit;
    final rates = {
      'hourly': l10n.studioRateHourly,
      'daily': l10n.studioRateDaily,
      'weekly': l10n.studioRateWeekly,
      'monthly': l10n.studioRateMonthly,
      'yearly': l10n.studioRateYearly,
      'one_time': l10n.studioRateOneTime,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StudioField(
          label: l10n.studioPrice,
          value: plainNumber(d.price),
          hintText: 'e.g. 15000',
          number: true,
          required: true,
          errorText:
              state.showErrors && state.missingIn(StudioStep.offer).isNotEmpty
                  ? l10n.studioRequiredField
                  : null,
          onChanged: (v) {
            final n = double.tryParse(v);
            edit(
              (x) => n == null
                  ? x.copyWith(clearPrice: true)
                  : x.copyWith(price: n),
            );
          },
        ),
        Text(l10n.studioBillingRate, style: AppTypography.label()),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final entry in rates.entries)
              ChoiceChip(
                label: Text(entry.value),
                selected: d.billingRate == entry.key,
                onSelected: (_) =>
                    edit((x) => x.copyWith(billingRate: entry.key)),
              ),
          ],
        ),
        const SizedBox(height: 16),
        StudioField(
          label: l10n.studioExtraGuest,
          value: plainNumber(d.extraGuestRate),
          number: true,
          onChanged: (v) {
            final n = double.tryParse(v);
            if (n != null) edit((x) => x.copyWith(extraGuestRate: n));
          },
        ),
        _CancellationChoice(
          terms: d.cancellation,
          onChanged: (t) => edit((x) => x.copyWith(cancellation: t)),
        ),
      ],
    );
  }
}

/// The days the venue is closed (mobile#506): a month calendar where a tap
/// closes an open day and opens a closed one, as on the web's Venue Studio.
/// A saved venue also shows the days citizens booked, which stay as they are.
class _AvailabilityStep extends StatefulWidget {
  const _AvailabilityStep({
    required this.state,
    required this.ref,
    required this.id,
  });

  final VenueStudioState state;
  final WidgetRef ref;
  final String? id;

  @override
  State<_AvailabilityStep> createState() => _AvailabilityStepState();
}

class _AvailabilityStepState extends State<_AvailabilityStep> {
  late DateTime _month = _firstOf(DateTime.now());

  static DateTime _firstOf(DateTime d) => DateTime(d.year, d.month);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final material = MaterialLocalizations.of(context);
    final state = widget.state;
    final closed = state.closedDays;
    final controller = widget.ref.read(venueStudioProvider(widget.id).notifier);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final thisMonth = _firstOf(now);
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final firstWeekday = material.firstDayOfWeekIndex; // 0 is Sunday
    final lead = (_month.weekday % 7 - firstWeekday) % 7;
    final names = [
      for (var i = 0; i < 7; i++)
        material.narrowWeekdays[(firstWeekday + i) % 7],
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.id == null
              ? l10n.studioAvailabilityHint
              : l10n.studioAvailabilityHintSaved,
          style: AppTypography.body(size: 13, color: AppColors.textMuted),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            IconButton(
              tooltip: l10n.studioPrevMonth,
              onPressed: _month.isAfter(thisMonth)
                  ? () => setState(
                        () => _month = DateTime(_month.year, _month.month - 1),
                      )
                  : null,
              icon: const Icon(Icons.chevron_left_rounded),
            ),
            Expanded(
              child: Text(
                material.formatMonthYear(_month),
                textAlign: TextAlign.center,
                style: AppTypography.body(
                  weight: FontWeight.w600,
                  color: context.fox.ink,
                ),
              ),
            ),
            IconButton(
              tooltip: l10n.studioNextMonth,
              onPressed: () => setState(
                () => _month = DateTime(_month.year, _month.month + 1),
              ),
              icon: const Icon(Icons.chevron_right_rounded),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            for (final n in names)
              Expanded(
                child: Text(
                  n,
                  textAlign: TextAlign.center,
                  style: AppTypography.label(),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        GridView.count(
          crossAxisCount: 7,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 4,
          crossAxisSpacing: 4,
          children: [
            for (var i = 0; i < lead; i++) const SizedBox.shrink(),
            for (var day = 1; day <= daysInMonth; day++)
              _DayCell(
                day: DateTime(_month.year, _month.month, day),
                past: DateTime(_month.year, _month.month, day).isBefore(today),
                booked: state.bookedDays
                    .contains(DateTime(_month.year, _month.month, day)),
                closed:
                    closed.contains(DateTime(_month.year, _month.month, day)),
                onTap: () => controller
                    .toggleDay(DateTime(_month.year, _month.month, day)),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 16,
          runSpacing: 6,
          children: [
            if (widget.id != null)
              _Legend(color: AppColors.pink, label: l10n.studioDayBooked),
            _Legend(color: AppColors.textMuted, label: l10n.studioDayClosed),
            _Legend(
              color: AppColors.borderStrong,
              label: l10n.studioDayOpen,
              outlined: true,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          l10n.studioDaysClosedCount(
            closed.where((d) => !d.isBefore(today)).length,
          ),
          style: AppTypography.body(size: 13),
        ),
        if (state.daysFailed)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              l10n.studioDayFailed,
              style: AppTypography.body(size: 13, color: AppColors.error),
            ),
          ),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.past,
    required this.booked,
    required this.closed,
    required this.onTap,
  });

  final DateTime day;
  final bool past;
  final bool booked;
  final bool closed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final label = booked
        ? l10n.studioDayBooked
        : closed
            ? l10n.studioDayClosed
            : l10n.studioDayOpen;
    final tappable = !past && !booked;
    final Color fill;
    final Color text;
    if (booked) {
      fill = AppColors.pink.withValues(alpha: 0.35);
      text = AppColors.textPrimary;
    } else if (closed && !past) {
      fill = AppColors.textMuted;
      text = AppColors.canvas;
    } else {
      fill = AppColors.clear;
      text = past ? AppColors.textFaint : AppColors.textPrimary;
    }
    return Semantics(
      button: tappable,
      enabled: tappable,
      label: l10n.studioDaySemantics(
        MaterialLocalizations.of(context).formatFullDate(day),
        label,
      ),
      excludeSemantics: true,
      child: InkWell(
        key: Key('day-${dayKey(day)}'),
        onTap: tappable ? onTap : null,
        borderRadius: AppRadius.brMd,
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: fill,
            borderRadius: AppRadius.brMd,
            border: Border.all(
              color: past || booked || closed
                  ? AppColors.clear
                  : AppColors.borderStrong,
            ),
          ),
          child: Text(
            '${day.day}',
            style: AppTypography.body(size: 13, color: text),
          ),
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({
    required this.color,
    required this.label,
    this.outlined = false,
  });

  final Color color;
  final String label;
  final bool outlined;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: outlined ? AppColors.clear : color,
              shape: BoxShape.circle,
              border: outlined ? Border.all(color: color) : null,
            ),
          ),
          const SizedBox(width: 6),
          Text(label, style: AppTypography.label()),
        ],
      );
}

/// How the venue will look, and what it still needs before it can go.
class _ReviewStep extends StatelessWidget {
  const _ReviewStep({required this.state, required this.onGo});

  final VenueStudioState state;
  final ValueChanged<StudioStep> onGo;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final d = state.draft;
    final labels = _missingLabels(l10n);
    final place = [d.city, d.country].where((p) => p.trim().isNotEmpty);
    final overlapping = state.overlapping;
    return StudioReview(
      title: d.name.trim().isEmpty ? l10n.studioTitleNew : d.name.trim(),
      coverUrl: d.photos.isEmpty ? null : d.photos.first.url,
      hasVideo: d.video != null,
      lines: [
        if (d.price != null) formatMoney(d.price!, kBaseCurrency),
        if (place.isNotEmpty) place.join(', '),
        if (d.capacity != null) '${l10n.studioCapacity}: ${d.capacity}',
      ],
      missing: [
        for (final key in d.missing)
          (
            label: labels[key] ?? key,
            onTap: () => onGo(state.stepOf(key)),
          ),
      ],
      notes: [
        if (overlapping.isNotEmpty)
          StudioNote(text: l10n.studioOverlap(overlapping.join(', '))),
      ],
    );
  }
}

/// Flexible or Non-refundable (mobile#502), as on the web. Flexible asks for
/// the refund and how long before the booking it applies; Non-refundable asks
/// nothing. The sentence guests will see is shown under the choice.
class _CancellationChoice extends StatelessWidget {
  const _CancellationChoice({required this.terms, required this.onChanged});

  final CancellationTerms? terms;
  final ValueChanged<CancellationTerms> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final t = terms;
    final flexible = t != null && !t.nonRefundable;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.studioCancellation, style: AppTypography.label()),
        const SizedBox(height: 8),
        _PolicyOption(
          key: const Key('cancel-flexible'),
          title: l10n.studioCancelFlexible,
          hint: l10n.studioCancelFlexibleHint,
          selected: flexible,
          onTap: () {
            if (!flexible) onChanged(const CancellationTerms.flexible());
          },
        ),
        const SizedBox(height: 8),
        _PolicyOption(
          key: const Key('cancel-non-refundable'),
          title: l10n.studioCancelNonRefundable,
          hint: l10n.studioCancelNonRefundableHint,
          selected: t?.nonRefundable ?? false,
          onTap: () => onChanged(const CancellationTerms.nonRefundable()),
        ),
        if (flexible) ...[
          const SizedBox(height: 14),
          Text(l10n.studioCancelRefund, style: AppTypography.label()),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final p in {
                ...CancellationTerms.percentChoices,
                t.refundPercent,
              }.toList()
                ..sort())
                ChoiceChip(
                  label: Text(l10n.studioCancelPercent(p)),
                  selected: t.refundPercent == p,
                  onSelected: (_) => onChanged(
                    CancellationTerms.flexible(
                      refundPercent: p,
                      hoursBefore: t.hoursBefore,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(l10n.studioCancelDeadline, style: AppTypography.label()),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final h in {
                ...CancellationTerms.hourChoices,
                t.hoursBefore,
              }.toList()
                ..sort())
                ChoiceChip(
                  label: Text(
                    l10n.studioCancelBefore(cancellationDeadline(l10n, h)),
                  ),
                  selected: t.hoursBefore == h,
                  onSelected: (_) => onChanged(
                    CancellationTerms.flexible(
                      refundPercent: t.refundPercent,
                      hoursBefore: h,
                    ),
                  ),
                ),
            ],
          ),
        ],
        if (t != null) ...[
          const SizedBox(height: 12),
          Text(
            l10n.studioCancelPreview(cancellationTermsText(l10n, t)),
            key: const Key('cancel-preview'),
            style: AppTypography.body(size: 13, color: AppColors.textMuted),
          ),
        ],
      ],
    );
  }
}

/// One choice of [_CancellationChoice]: a radio mark, a title and a line.
class _PolicyOption extends StatelessWidget {
  const _PolicyOption({
    required this.title,
    required this.hint,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final String title;
  final String hint;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        inMutuallyExclusiveGroup: true,
        checked: selected,
        button: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.brMd,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: selected ? AppColors.accentTintBg : AppColors.clear,
              borderRadius: AppRadius.brMd,
              border: Border.all(
                color: selected
                    ? AppColors.accentTintBorder
                    : AppColors.borderStrong,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_unchecked_rounded,
                  size: 20,
                  color: selected ? AppColors.accent : AppColors.textMuted,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTypography.body(
                          weight: FontWeight.w600,
                          color: context.fox.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        hint,
                        style: AppTypography.body(
                          size: 13,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}
