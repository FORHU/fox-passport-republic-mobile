import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/spaces/data/spaces_repository.dart';
import 'package:flutter_template/features/spaces/domain/event_detail.dart';
import 'package:flutter_template/features/spaces/domain/event_draft.dart';
import 'package:flutter_template/features/spaces/domain/package_invite.dart';
import 'package:flutter_template/features/spaces/presentation/controllers/event_studio_controller.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/open_packages.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/package_invites.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/package_picker_sheet.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/studio_chrome.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/studio_fields.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/studio_media_step.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/currency/currency.dart';
import 'package:flutter_template/shared/currency/currency_providers.dart';
import 'package:flutter_template/shared/places/place_chooser.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/shared/widgets/photo_box.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:go_router/go_router.dart';

/// Refuses typing that would take a text over [max] words, as the web does.
class WordLimitFormatter extends TextInputFormatter {
  const WordLimitFormatter(this.max);

  final int max;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) =>
      countWords(newValue.text) > max ? oldValue : newValue;
}

/// Creates an event, or edits one the person already has, in steps: basics,
/// location, photos and video, the core package and a final review. It
/// follows the web's event builder, so an event made on either behaves the
/// same on the other.
class EventStudioPage extends ConsumerWidget {
  const EventStudioPage({this.eventId, super.key});

  /// The event to edit; null to start a new one.
  final String? eventId;

  Future<SaveOutcome> _save(
    BuildContext context,
    WidgetRef ref, {
    required bool submit,
  }) async {
    final l10n = context.l10n;
    final outcome = await ref
        .read(eventStudioProvider(eventId).notifier)
        .save(submit: submit);
    if (!context.mounted) return outcome;
    final state = ref.read(eventStudioProvider(eventId));
    switch (outcome) {
      case SaveOutcome.blocked:
        if (state.error == 'title') {
          showTopToast(context, l10n.esNeedsTitle);
          ref
              .read(eventStudioProvider(eventId).notifier)
              .goTo(EventStep.basics);
        }
        if (state.error == 'eventPrice') {
          showTopToast(context, l10n.esNeedsEventPrice);
          ref
              .read(eventStudioProvider(eventId).notifier)
              .goTo(EventStep.basics);
        }
        if (state.error == 'pin') showTopToast(context, l10n.esNeedsPin);
      case SaveOutcome.failed:
        showTopToast(
          context,
          state.errorDetail?.isNotEmpty ?? false
              ? state.errorDetail!
              : l10n.esSaveFailed,
        );
      case SaveOutcome.partial:
        ref.invalidate(myEventsProvider);
        showTopToast(context, l10n.esPartial);
      case SaveOutcome.saved:
        ref.invalidate(myEventsProvider);
        showTopToast(
          context,
          state.status == 'draft' ? l10n.esSavedDraft : l10n.esSavedChanges,
        );
      case SaveOutcome.submitted:
        ref.invalidate(myEventsProvider);
        showTopToast(context, l10n.esSubmitted);
        if (context.canPop()) context.pop();
    }
    return outcome;
  }

  /// Keeps what is there from any step, then leaves, as the venue studio
  /// does.
  Future<void> _saveAndLeave(BuildContext context, WidgetRef ref) async {
    final outcome = await _save(context, ref, submit: false);
    if (!context.mounted) return;
    if (outcome == SaveOutcome.saved && context.canPop()) context.pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final state = ref.watch(eventStudioProvider(eventId));
    final controller = ref.read(eventStudioProvider(eventId).notifier);
    final step = state.step;
    // An event already sent can only have its changes saved.
    final isDraft = state.isNew || state.status == 'draft';
    final needs = state.showErrors ? state.missingIn(step) : const <String>[];

    return StudioScaffold(
      title: eventId == null ? l10n.esTitleNew : l10n.esTitleEdit,
      steps: [for (final s in EventStep.values) _stepLabel(l10n, s)],
      current: step.index,
      onSelectStep: (i) => controller.goTo(EventStep.values[i]),
      loading: state.loading,
      loadFailed: state.loadFailed,
      onRetry: () => ref.invalidate(eventStudioProvider(eventId)),
      dirty: state.dirty,
      saving: state.saving,
      live: !isDraft,
      onSaveDraft: () => _saveAndLeave(context, ref),
      onBack: controller.back,
      onNext: controller.next,
      finalActions: StudioFinalActions(
        submitLabel: isDraft ? l10n.esSubmit : l10n.esSaveChanges,
        onSubmit: !isDraft
            ? () => _save(context, ref, submit: false)
            : state.canSubmit
                ? () => _save(context, ref, submit: true)
                : null,
        saving: state.saving,
      ),
      children: [
        if (needs.isNotEmpty)
          StudioNeeds(
            items: [for (final key in needs) _missingLabel(l10n, key)],
          ),
        switch (step) {
          EventStep.basics => _BasicsStep(id: eventId),
          EventStep.location => _LocationStep(id: eventId),
          EventStep.media => _MediaStep(id: eventId),
          EventStep.package => _PackageStep(id: eventId),
          EventStep.review => _ReviewStep(id: eventId),
        },
      ],
    );
  }
}

String _stepLabel(AppLocalizations l10n, EventStep step) => switch (step) {
      EventStep.basics => l10n.esStepBasics,
      EventStep.location => l10n.esStepLocation,
      EventStep.media => l10n.studioStepMedia,
      EventStep.package => l10n.esStepPackage,
      EventStep.review => l10n.esStepReview,
    };

/// What each key of [EventStudioState.missingIn] is called to the host.
String _missingLabel(AppLocalizations l10n, String key) => switch (key) {
      'title' => l10n.esTitle,
      'category' => l10n.esCategory,
      'categoryOther' => l10n.esReadyOther,
      'eventPrice' => l10n.esEventPrice,
      _ => key,
    };

// -- Steps -------------------------------------------------------------------

class _BasicsStep extends ConsumerWidget {
  const _BasicsStep({required this.id});

  final String? id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final state = ref.watch(eventStudioProvider(id));
    final d = state.draft;
    final edit = ref.read(eventStudioProvider(id).notifier).edit;
    final missing =
        state.showErrors ? state.missingIn(EventStep.basics) : const <String>[];
    String? errorFor(String key) =>
        missing.contains(key) ? l10n.studioRequiredField : null;
    final categories = {
      'Corporate': l10n.esCatCorporate,
      'Birthday': l10n.esCatBirthday,
      'Wedding': l10n.esCatWedding,
      'Social': l10n.esCatSocial,
      'Other': l10n.esCatOther,
    };
    final words = d.words;
    final countColor = words >= maxEventWords
        ? context.fox.danger
        : words >= 450
            ? context.fox.socialText
            : words >= recommendedEventWords
                ? context.fox.primaryStrong
                : context.fox.muted;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StudioCard(
          title: l10n.esCardDetails,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StudioField(
                label: l10n.esTitle,
                errorText: errorFor('title'),
                value: d.title,
                onChanged: (v) => edit((x) => x.copyWith(title: v)),
              ),
              Text(l10n.esCategory, style: AppTypography.label()),
              if (errorFor('category') != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    errorFor('category')!,
                    style: AppTypography.body(
                      size: 12,
                      color: context.fox.danger,
                    ),
                  ),
                ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final entry in categories.entries)
                    FoxChip(
                      label: entry.value,
                      selected: d.category == entry.key,
                      onTap: () => edit((x) => x.copyWith(category: entry.key)),
                    ),
                ],
              ),
              if (d.category == 'Other') ...[
                const SizedBox(height: 12),
                StudioField(
                  label: l10n.esCatOtherHint,
                  errorText: errorFor('categoryOther'),
                  value: d.categoryOther,
                  onChanged: (v) => edit((x) => x.copyWith(categoryOther: v)),
                ),
              ] else
                const SizedBox(height: 16),
              Row(
                children: [
                  Text(l10n.esDescription, style: AppTypography.label()),
                  const SizedBox(width: 12),
                  // Takes what is left and wraps, so a large font cannot push
                  // the row wider than the screen.
                  Expanded(
                    child: Text(
                      [
                        l10n.esWordCount(words),
                        if (words > 0 && words < recommendedEventWords)
                          l10n.esWordsToGo(recommendedEventWords - words),
                      ].join(' · '),
                      textAlign: TextAlign.end,
                      style: AppTypography.label(color: countColor),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              StudioField(
                label: l10n.esDescription,
                value: d.description,
                maxLines: 6,
                formatters: const [WordLimitFormatter(maxEventWords)],
                onChanged: (v) => edit((x) => x.copyWith(description: v)),
              ),
            ],
          ),
        ),
        StudioCard(
          title: l10n.esCardGuests,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StudioField(
                label: l10n.esAttendees,
                value: d.maxAttendees > 0 ? '${d.maxAttendees}' : '',
                number: true,
                formatters: [FilteringTextInputFormatter.digitsOnly],
                onChanged: (v) => edit(
                  (x) => x.copyWith(maxAttendees: int.tryParse(v) ?? 0),
                ),
              ),
              // Per day (the default) or once for the whole event (api#858).
              Text(l10n.esBilling, style: AppTypography.label()),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final (value, label) in [
                    ('per_day', l10n.packagePerDay),
                    ('per_event', l10n.packagePerEvent),
                  ])
                    FoxChip(
                      label: label,
                      selected: d.billing == value,
                      onTap: () => edit((x) => x.copyWith(billing: value)),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                d.billing == 'per_event'
                    ? l10n.esBillingPerEventHint
                    : l10n.esBillingPerDayHint,
                style: AppTypography.body(size: 12, color: context.fox.muted),
              ),
              if (d.billing == 'per_event') ...[
                const SizedBox(height: 12),
                StudioField(
                  label: l10n.esEventPrice,
                  value: plainNumber(d.eventPrice),
                  number: true,
                  required: true,
                  formatters: const [PriceFormatter()],
                  errorText: errorFor('eventPrice'),
                  onChanged: (v) {
                    final price = double.tryParse(v);
                    edit(
                      (x) => x.copyWith(
                        eventPrice: price,
                        clearEventPrice: price == null,
                      ),
                    );
                  },
                ),
              ],
              const SizedBox(height: 16),
              if (state.policies.isNotEmpty) ...[
                Text(l10n.esPolicy, style: AppTypography.label()),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final policy in state.policies)
                      FoxChip(
                        label: policy.name,
                        selected: d.cancellationPolicyId == policy.id,
                        onTap: () => edit(
                          (x) => x.copyWith(cancellationPolicyId: policy.id),
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _LocationStep extends ConsumerWidget {
  const _LocationStep({required this.id});

  final String? id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final state = ref.watch(eventStudioProvider(id));
    final studio = ref.read(eventStudioProvider(id).notifier);
    final d = state.draft;
    return StudioCard(
      hint: l10n.esLocationHint,
      child: PlaceFields(
        country: d.country,
        state: d.state,
        city: d.city,
        countries: state.countries,
        states: state.states,
        cities: state.cities,
        locating: state.locating,
        locateProblem: state.locateProblem,
        onCountryText: (v) => studio.edit((x) => x.copyWith(country: v)),
        onStateText: (v) => studio.edit((x) => x.copyWith(state: v)),
        onCityText: studio.pickCity,
        onPickCountry: studio.pickCountry,
        onPickState: studio.pickState,
        onUseMyLocation: studio.useMyLocation,
      ),
    );
  }
}

/// Photos and the video, through the media step every studio shares.
class _MediaStep extends ConsumerWidget {
  const _MediaStep({required this.id});

  final String? id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final state = ref.watch(eventStudioProvider(id));
    final studio = ref.read(eventStudioProvider(id).notifier);
    final photos = state.draft.photos;
    return StudioMediaStep(
      photos: photos,
      photosBusy: state.uploading,
      photosHint: l10n.esPhotosHint,
      onAddPhotos: () async {
        final chosen =
            await pickStudioPhotos(ref, maxEventPhotos - photos.length);
        for (final photo in chosen) {
          await studio.addPhoto(photo);
        }
      },
      onRemovePhoto: studio.removePhoto,
      photoError: state.error != 'photo'
          ? null
          : state.errorDetail == null
              ? l10n.esPhotoFailed
              : l10n.studioPhotoFailedWhy(state.errorDetail!),
      video: state.draft.video,
      videoUploading: state.uploadingVideo,
      onAddVideo: () => pickStudioVideo(
        ref,
        onTooLarge: studio.videoTooLarge,
        onPicked: studio.addVideo,
      ),
      onRemoveVideo: studio.removeVideo,
      videoError: studioVideoError(l10n, state.videoError),
    );
  }
}

class _PackageStep extends ConsumerWidget {
  const _PackageStep({required this.id});

  final String? id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final state = ref.watch(eventStudioProvider(id));
    final studio = ref.read(eventStudioProvider(id).notifier);
    final money = ref.watch(moneyFormatterProvider);
    final locale = Localizations.localeOf(context).toString();
    String fmt(num v) => money.format(v, kBaseCurrency, locale: locale);

    final d = state.draft;
    final venue = d.venue;
    final others = [
      for (final i in d.items)
        if (!i.isVenue) i,
    ];
    final totals = d.totals;

    Widget addTile(IconData icon, String label, ResourceBucket bucket) =>
        Expanded(
          child: _AddTile(
            icon: icon,
            label: label,
            onTap: () => showPackagePicker(
              context,
              studioId: id,
              start: bucket,
            ),
          ),
        );

    final savedId = state.eventId;
    // Swap: take the declined or expired Supplier out and pick another from
    // the same list; saving asks the new one (api#462).
    void swap(PackageItem item) {
      studio.removeItem(item.id);
      unawaited(
        showPackagePicker(context, studioId: id, start: bucketOf(item)),
      );
    }

    final answers = [
      for (final i in d.items)
        if (state.invites[i.id] case final answer?) answer,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (answers.isNotEmpty) ...[
          _AnswerCounts(answers),
          const SizedBox(height: 12),
        ],
        // Providers and venues apply to a saved package from Open packages
        // (api#460); the Event Foxer answers them here.
        if (savedId != null) ...[
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => PackageApplicationsPage(
                    templateId: savedId,
                    packageName: d.title,
                  ),
                ),
              ),
              icon: const Icon(Icons.inbox_outlined, size: 18),
              label: Text(l10n.openApplications),
            ),
          ),
          const SizedBox(height: 12),
        ],
        StudioCard(
          title: l10n.esVenueSlot,
          child: venue == null
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => showPackagePicker(context, studioId: id),
                      icon: const Icon(Icons.apartment_rounded, size: 18),
                      label: Text(l10n.esChooseVenue),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      l10n.esOrPlace,
                      style: AppTypography.body(
                        size: 13,
                        color: context.fox.muted,
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Tapping the chosen Place again goes back to a venue.
                    PlaceChooser(
                      selected: d.placeId,
                      onPick: (p) =>
                          studio.selectPlace(p.id == d.placeId ? null : p.id),
                    ),
                  ],
                )
              : _ItemTile(
                  item: venue,
                  invite: state.invites[venue.id],
                  price: fmt(venue.price),
                  listed: venue.agreedPrice == null ? null : fmt(venue.cost),
                  onTap: () => _editItem(context, id, venue.id),
                  onSwap: () => swap(venue),
                  onRemove: () => studio.removeItem(venue.id),
                ),
        ),
        if (d.pinCleared && d.placeId == null)
          _NewPinCard(draft: d, onUseVenue: studio.useVenuePin),
        StudioCard(
          title: l10n.esPackageItems,
          hint: others.isEmpty ? l10n.esPackageEmpty : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final item in others) ...[
                _ItemTile(
                  item: item,
                  invite: state.invites[item.id],
                  price: fmt(item.price),
                  listed: item.agreedPrice == null ? null : fmt(item.cost),
                  onTap: () => _editItem(context, id, item.id),
                  onSwap: () => swap(item),
                  onRemove: () => studio.removeItem(item.id),
                ),
                const SizedBox(height: 8),
              ],
              if (others.isNotEmpty) const SizedBox(height: 4),
              Text(l10n.esAddHint, style: AppTypography.label()),
              const SizedBox(height: 8),
              Row(
                children: [
                  addTile(
                    Icons.music_note_rounded,
                    l10n.esAddTalent,
                    ResourceBucket.talent,
                  ),
                  const SizedBox(width: 8),
                  addTile(
                    Icons.room_service_outlined,
                    l10n.esAddServices,
                    ResourceBucket.service,
                  ),
                  const SizedBox(width: 8),
                  addTile(
                    Icons.speaker_outlined,
                    l10n.esAddEquipment,
                    ResourceBucket.equipment,
                  ),
                ],
              ),
            ],
          ),
        ),
        _Breakdown(
          venue: fmt(totals.venue),
          talent: fmt(totals.talent),
          services: fmt(totals.services),
          total: fmt(totals.base),
          // A per-event package has the price its host set (api#858).
          suggested: d.billing == 'per_event' ? null : fmt(totals.suggested),
          margin: d.marginPct,
          onMargin: studio.setMargin,
        ),
      ],
    );
  }
}

/// A square button that adds one kind of thing to the package.
class _AddTile extends StatelessWidget {
  const _AddTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: AppRadius.brMd,
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 76),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
        decoration: BoxDecoration(
          color: context.fox.ground,
          borderRadius: AppRadius.brMd,
          border: Border.all(color: context.fox.lineStrong),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: context.fox.primaryStrong),
            const SizedBox(height: 6),
            Text(
              label,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.body(size: 12),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> _editItem(BuildContext context, String? id, String itemId) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: context.fox.surface,
    builder: (_) => _EditItemSheet(studioId: id, itemId: itemId),
  );
}

class _ItemTile extends StatelessWidget {
  const _ItemTile({
    required this.item,
    required this.price,
    required this.listed,
    required this.onTap,
    this.invite,
    this.onSwap,
    this.onRemove,
  });

  final PackageItem item;

  /// The Provider's answer when this line is an invite (api#447).
  final LineInvite? invite;
  final String price;

  /// The listed price, shown when a different one was agreed.
  final String? listed;
  final VoidCallback onTap;

  /// For a declined or expired Supplier: pick another, or take it out
  /// (api#462; there is no offering a new price, #264 C6).
  final VoidCallback? onSwap;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final answer = invite;
    final declined = answer?.needsAction ?? false;
    final why = answer?.status == InviteStatus.declined
        ? _declineText(l10n, answer!)
        : null;
    final daysLeft = answer?.daysLeft(DateTime.now());
    return Material(
      color: context.fox.ground,
      borderRadius: AppRadius.brCard,
      child: InkWell(
        borderRadius: AppRadius.brCard,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: AppRadius.brCard,
            // A declined Supplier is the one to act on (canvas "Package
            // builder").
            border: Border.all(
              color: declined ? context.fox.danger : context.fox.line,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  PhotoBox(
                    url: item.imageUrl,
                    width: 48,
                    height: 48,
                    radius: 12,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.body(),
                        ),
                        Text(
                          item.isOptional && !item.isVenue
                              ? l10n.esOptional
                              : l10n.esRequired,
                          style: AppTypography.label(),
                        ),
                        if (answer != null) _InviteChip(answer.status),
                        if (daysLeft != null)
                          Text(
                            daysLeft == 0
                                ? l10n.esExpiresToday
                                : l10n.esExpiresIn(daysLeft),
                            style: AppTypography.body(
                              size: 12,
                              color: context.fox.muted,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(price, style: AppTypography.body(size: 13)),
                      if (listed != null)
                        Text(
                          l10n.esListed(listed!),
                          style: AppTypography.label(),
                        ),
                    ],
                  ),
                ],
              ),
              if (why != null) ...[
                const SizedBox(height: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: context.fox.chip,
                    borderRadius: AppRadius.brMd,
                  ),
                  child: Text(
                    why,
                    style: AppTypography.body(
                      size: 13,
                      color: context.fox.ink,
                    ),
                  ),
                ),
              ],
              if (declined && (onSwap != null || onRemove != null)) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    if (onSwap != null)
                      Expanded(
                        child: FoxButton(
                          label: l10n.esSwap,
                          onPressed: onSwap,
                          variant: FoxButtonVariant.secondary,
                          height: 44,
                          expand: true,
                        ),
                      ),
                    if (onSwap != null && onRemove != null)
                      const SizedBox(width: 8),
                    if (onRemove != null)
                      Expanded(
                        child: FoxButton(
                          label: l10n.esRemoveShort,
                          onPressed: onRemove,
                          variant: FoxButtonVariant.secondary,
                          height: 44,
                          expand: true,
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// How the package's Suppliers stand: Accepted, Waiting, Declined (expired
/// counted with declined), as the canvas "Package builder" shows them.
class _AnswerCounts extends StatelessWidget {
  const _AnswerCounts(this.invites);

  final Iterable<LineInvite> invites;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    int count(bool Function(LineInvite) test) => invites.where(test).length;
    Widget tile(int n, String label, Color color) => Expanded(
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: context.fox.surface,
              borderRadius: AppRadius.brMd,
              border: Border.all(color: context.fox.line),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$n',
                  style: AppTypography.display(size: 18, color: color),
                ),
                Text(label, style: AppTypography.body(size: 12)),
              ],
            ),
          ),
        );
    return Row(
      children: [
        tile(
          count((i) => i.status == InviteStatus.accepted),
          l10n.esInviteAccepted,
          context.fox.success,
        ),
        const SizedBox(width: 8),
        tile(
          count((i) => i.status == InviteStatus.pending),
          l10n.esInviteWaiting,
          context.fox.socialText,
        ),
        const SizedBox(width: 8),
        tile(
          count((i) => i.needsAction),
          l10n.esInviteDeclined,
          context.fox.danger,
        ),
      ],
    );
  }
}

/// The Provider's reason and note, as the builder shows a decline:
/// `Price too low: "…"`. Null when they gave neither.
String? _declineText(AppLocalizations l10n, LineInvite answer) {
  final reason = answer.reason;
  final note = answer.note;
  final label = reason == null ? null : inviteReasonLabel(l10n, reason);
  if (label != null && note != null) {
    return l10n.esInviteReasonNote(label, note);
  }
  return label ?? (note == null ? null : '“$note”');
}

/// Where an invited line stands: Accepted, Waiting or Declined (api#447).
class _InviteChip extends StatelessWidget {
  const _InviteChip(this.status);

  final InviteStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (label, icon, color) = switch (status) {
      InviteStatus.accepted => (
          l10n.esInviteAccepted,
          Icons.check_rounded,
          context.fox.success,
        ),
      InviteStatus.pending => (
          l10n.esInviteWaiting,
          Icons.schedule_rounded,
          context.fox.socialText,
        ),
      InviteStatus.declined => (
          l10n.esInviteDeclined,
          Icons.close_rounded,
          context.fox.danger,
        ),
      InviteStatus.expired => (
          l10n.esInviteExpired,
          Icons.timer_off_outlined,
          context.fox.muted,
        ),
      InviteStatus.other => (null, null, context.fox.muted),
    };
    if (label == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(label, style: AppTypography.body(size: 12, color: color)),
        ],
      ),
    );
  }
}

/// Changes what was agreed for one item, whether it is optional, or takes it
/// out of the package.
class _EditItemSheet extends ConsumerWidget {
  const _EditItemSheet({required this.studioId, required this.itemId});

  final String? studioId;
  final String itemId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final state = ref.watch(eventStudioProvider(studioId));
    final studio = ref.read(eventStudioProvider(studioId).notifier);
    final money = ref.watch(moneyFormatterProvider);
    final locale = Localizations.localeOf(context).toString();
    final item = state.draft.items.where((i) => i.id == itemId).firstOrNull;
    // Taken out (here or elsewhere): nothing left to edit.
    if (item == null) return const SizedBox.shrink();

    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.esEditItem(item.name),
            style: AppTypography.display(size: 18),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.esListed(
              money.format(item.cost, kBaseCurrency, locale: locale),
            ),
            style: AppTypography.body(size: 13, color: context.fox.muted),
          ),
          const SizedBox(height: 16),
          StudioField(
            label: l10n.esAgreedPrice,
            value: item.agreedPrice == null ? '' : _plain(item.agreedPrice!),
            number: true,
            onChanged: (v) {
              final price = double.tryParse(v);
              if (price == null || price < 0) {
                studio.updateItem(itemId, clearPrice: true);
              } else {
                studio.updateItem(itemId, agreedPrice: price);
              }
            },
          ),
          // Every event has a venue (api#477): it is never optional.
          if (!item.isVenue)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.esOptional),
              value: item.isOptional,
              activeThumbColor: context.fox.primaryStrong,
              onChanged: (v) => studio.updateItem(itemId, isOptional: v),
            ),
          const SizedBox(height: 8),
          Row(
            children: [
              TextButton(
                onPressed: () {
                  studio.removeItem(itemId);
                  Navigator.of(context).pop();
                },
                child: Text(
                  l10n.esRemove,
                  style: TextStyle(color: context.fox.danger),
                ),
              ),
              const Spacer(),
              FoxButton(
                label: l10n.esDone,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// A price without a pointless ".0".
  static String _plain(double v) =>
      v == v.roundToDouble() ? '${v.round()}' : '$v';
}

class _Breakdown extends StatelessWidget {
  const _Breakdown({
    required this.venue,
    required this.talent,
    required this.services,
    required this.total,
    required this.suggested,
    required this.margin,
    required this.onMargin,
  });

  final String venue;
  final String talent;
  final String services;
  final String total;

  /// Null hides the margin and the price it suggests.
  final String? suggested;
  final int margin;
  final ValueChanged<int> onMargin;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget line(String label, String value, {bool bold = false}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: bold ? AppTypography.body() : AppTypography.label(),
                ),
              ),
              Text(
                value,
                style: bold
                    ? AppTypography.display(size: 15)
                    : AppTypography.body(size: 13),
              ),
            ],
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StudioCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              line(l10n.esCostVenue, venue),
              line(l10n.esCostTalent, talent),
              line(l10n.esCostServices, services),
              const Divider(height: 20),
              line(l10n.esCostTotal, total, bold: true),
              if (suggested != null) ...[
                const SizedBox(height: 14),
                Text(l10n.esMargin, style: AppTypography.label()),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<int>(
                    showSelectedIcon: false,
                    segments: [
                      for (final pct in const [0, 10, 20, 30, 40])
                        ButtonSegment(value: pct, label: Text('$pct%')),
                    ],
                    selected: {margin},
                    onSelectionChanged: (s) => onMargin(s.first),
                  ),
                ),
              ],
            ],
          ),
        ),
        if (suggested case final price?)
          StudioCard(
            tinted: true,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.esSuggested,
                    style: AppTypography.body(color: context.fox.ink),
                  ),
                ),
                Text(
                  price,
                  style: AppTypography.display(
                    size: 26,
                    color: context.fox.primaryStrong,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _ReviewStep extends ConsumerWidget {
  const _ReviewStep({required this.id});

  final String? id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final state = ref.watch(eventStudioProvider(id));
    final d = state.draft;

    final labels = {
      'title': l10n.esReadyTitle,
      'category': l10n.esReadyCategory,
      'venue': l10n.esReadyVenue,
      'gallery': l10n.esReadyGallery,
      'description': l10n.esReadyDescription,
    };

    Widget row(String label, {required bool met, required bool required}) =>
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              Icon(
                met
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                size: 20,
                color: met
                    ? context.fox.success
                    : required
                        ? context.fox.socialText
                        : context.fox.muted,
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(label)),
              Text(
                required ? l10n.esRequired : l10n.esRecommended,
                style: AppTypography.label(),
              ),
            ],
          ),
        );

    final place = [d.city, d.country].where((p) => p.trim().isNotEmpty);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StudioReview(
          title: d.title.trim().isEmpty ? l10n.esTitleNew : d.title.trim(),
          coverUrl: d.photos.isEmpty ? null : d.photos.first.url,
          hasVideo: d.video != null,
          lines: [
            if (place.isNotEmpty) place.join(', '),
            if (d.maxAttendees > 0) l10n.esGuestsLine(d.maxAttendees),
          ],
          missing: null,
        ),
        StudioCard(
          child: Row(
            children: [
              SizedBox.square(
                dimension: 64,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox.expand(
                      child: CircularProgressIndicator(
                        value: d.score / 100,
                        strokeWidth: 6,
                        color: context.fox.primaryStrong,
                        backgroundColor: context.fox.line,
                      ),
                    ),
                    Text(
                      '${d.score}%',
                      style: AppTypography.display(),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  l10n.esScore(d.score),
                  style: AppTypography.display(size: 18),
                ),
              ),
            ],
          ),
        ),
        StudioCard(
          child: Column(
            children: [
              for (final line in d.readiness)
                row(
                  labels[line.id] ?? line.id,
                  met: line.met,
                  required: line.required,
                ),
              // A category of Other also needs the host's own words.
              if (d.category == 'Other')
                row(
                  l10n.esReadyOther,
                  met: !d.categoryOtherMissing,
                  required: true,
                ),
              if (d.billing == 'per_event')
                row(
                  l10n.esEventPrice,
                  met: !d.eventPriceMissing,
                  required: true,
                ),
              // Every required Supplier has accepted (api#461).
              row(
                l10n.esReadySuppliers,
                met: state.suppliersNotReady.isEmpty,
                required: true,
              ),
            ],
          ),
        ),
        if (state.suppliersNotReady.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              l10n.esWaitingOn(
                state.suppliersNotReady.map((i) => i.name).join(', '),
              ),
              style:
                  AppTypography.body(size: 13, color: context.fox.socialText),
            ),
          ),
        if (!state.isNew && state.status != 'draft')
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              l10n.esNotDraft,
              style:
                  AppTypography.body(size: 13, color: context.fox.socialText),
            ),
          ),
        if (state.problems.isNotEmpty)
          StudioCard(
            title: l10n.esPartial,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final p in state.problems)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Text(
                      p.message.isEmpty
                          ? p.name
                          : l10n.esProblemLine(p.name, p.message),
                      style: AppTypography.body(
                        size: 13,
                        color: context.fox.danger,
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Asks for a public map pin after the event left a private Place (api#840).
class _NewPinCard extends StatelessWidget {
  const _NewPinCard({required this.draft, required this.onUseVenue});

  final EventDraft draft;
  final VoidCallback onUseVenue;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final muted = AppTypography.body(size: 13, color: context.fox.muted);
    if (!draft.needsPin) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Semantics(
          liveRegion: true,
          child: Text(l10n.esPinChosen, style: muted),
        ),
      );
    }
    return StudioCard(
      title: l10n.esPinTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.esPinBody, style: muted),
          const SizedBox(height: 12),
          if (draft.venueWithSpot != null) ...[
            OutlinedButton.icon(
              onPressed: onUseVenue,
              icon: const Icon(Icons.place_outlined, size: 18),
              label: Text(l10n.esPinUseVenue),
            ),
            const SizedBox(height: 8),
          ],
          Text(l10n.esPinOrHere, style: muted),
        ],
      ),
    );
  }
}
