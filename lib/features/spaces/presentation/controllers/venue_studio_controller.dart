import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/features/messages/data/photo_picker.dart';
import 'package:flutter_template/features/republic/data/media_picker.dart';
import 'package:flutter_template/features/spaces/data/spaces_repository.dart';
import 'package:flutter_template/features/spaces/domain/venue_detail.dart';
import 'package:flutter_template/features/spaces/domain/venue_draft.dart';
import 'package:flutter_template/shared/location/device_locator.dart';

/// The steps of the studio, in order.
enum StudioStep {
  basics,
  location,

  /// Photos and the optional video.
  media,

  /// What is included, the price and the cancellation terms.
  offer,
  availability,
  review,
}

/// Which of [VenueDraft.missing]'s keys each step is responsible for. A step
/// not listed here asks for nothing.
const _stepRequires = <StudioStep, Set<String>>{
  StudioStep.basics: {'name', 'category', 'description', 'capacity'},
  StudioStep.location: {'address', 'district', 'location'},
  StudioStep.media: {'photos'},
  StudioStep.offer: {'price'},
};

/// Where the studio stands while a host fills in a venue.
class VenueStudioState {
  const VenueStudioState({
    this.draft = const VenueDraft(),
    this.step = StudioStep.basics,
    this.loading = false,
    this.loadFailed = false,
    this.saving = false,
    this.pendingPhotos = const [],
    this.failedPhotos = 0,
    this.error,
    this.live = false,
    this.neighbours = const [],
    this.policies = const [],
    this.errorDetail,
    this.countries = const [],
    this.states = const [],
    this.cities = const [],
    this.districts = const [],
    this.countryCode,
    this.stateCode,
    this.bookedDays = const {},
    this.savedClosedDays = const {},
    this.daysFailed = false,
    this.locating = false,
    this.locateProblem,
    this.showErrors = false,
    this.dirty = false,
    this.uploadingVideo = false,
    this.videoError,
  });

  /// The video is uploading.
  final bool uploadingVideo;

  /// Why the last video did not go in: `large`, the server's words, or empty
  /// for no reason given.
  final String? videoError;

  final VenueDraft draft;
  final StudioStep step;

  /// True once the host tried to leave a step that is not complete, so its
  /// missing fields are flagged.
  final bool showErrors;

  /// Changes not saved yet: leaving asks first (mobile#501).
  final bool dirty;

  /// The API needs a name to keep a draft.
  bool get canSaveDraft => draft.name.trim().isNotEmpty;

  /// What the draft still lacks on [s], in the order the steps ask for it.
  List<String> missingIn(StudioStep s) {
    final wanted = _stepRequires[s] ?? const <String>{};
    return [
      for (final key in draft.missing)
        if (wanted.contains(key)) key,
    ];
  }

  /// The step that asks for [key], one of [VenueDraft.missing]'s.
  StudioStep stepOf(String key) => _stepRequires.entries
      .firstWhere(
        (e) => e.value.contains(key),
        orElse: () => const MapEntry(StudioStep.basics, <String>{}),
      )
      .key;

  /// Reading the venue to edit.
  final bool loading;
  final bool loadFailed;
  final bool saving;

  /// Photos chosen and still uploading, shown as previews until they land
  /// (mobile#499).
  final List<PickedPhoto> pendingPhotos;
  bool get uploading => pendingPhotos.isNotEmpty;

  /// How many of the last photos chosen did not upload.
  final int failedPhotos;

  /// Why the last save or upload did not work, in words for the host.
  final String? error;

  /// The venue being edited is already live, so saving keeps it live.
  final bool live;
  final List<VenueBoundary> neighbours;
  final List<CancellationPolicyOption> policies;

  /// What the server said when the last upload or save was refused.
  final String? errorDetail;

  /// The dropdowns for the venue's place, narrowing country to state to city.
  final List<PlaceOption> countries;
  final List<PlaceOption> states;
  final List<String> cities;

  /// The barangays of the chosen Philippine city.
  final List<String> districts;
  final String? countryCode;
  final String? stateCode;

  /// A saved venue's days citizens booked, and those it closed (mobile#506).
  /// A new venue has none booked; its closed days are in the draft.
  final Set<DateTime> bookedDays;
  final Set<DateTime> savedClosedDays;

  /// The last day could not be closed or opened.
  final bool daysFailed;

  /// Finding the phone's position for the pin.
  final bool locating;

  /// Why that did not work: `denied`, `off` or `failed`.
  final String? locateProblem;

  /// Names of the venues whose service area this one runs into.
  ///
  /// None now: a venue no longer draws an area, only drops its pin and picks
  /// a coverage area (mobile#498), so venues no longer run into each other.
  List<String> get overlapping => const [];

  bool get canSubmit => draft.readyToSubmit && overlapping.isEmpty;

  /// The days the venue is closed: chosen in the draft while new, or saved.
  Set<DateTime> get closedDays => {...draft.closedDays, ...savedClosedDays};

  VenueStudioState copyWith({
    VenueDraft? draft,
    StudioStep? step,
    bool? loading,
    bool? loadFailed,
    bool? saving,
    List<PickedPhoto>? pendingPhotos,
    int? failedPhotos,
    String? error,
    bool clearError = false,
    bool? live,
    List<VenueBoundary>? neighbours,
    List<CancellationPolicyOption>? policies,
    String? errorDetail,
    List<PlaceOption>? countries,
    List<PlaceOption>? states,
    List<String>? cities,
    List<String>? districts,
    String? countryCode,
    String? stateCode,
    Set<DateTime>? bookedDays,
    Set<DateTime>? savedClosedDays,
    bool? daysFailed,
    bool clearStateCode = false,
    bool? locating,
    String? locateProblem,
    bool clearLocateProblem = false,
    bool? showErrors,
    bool? dirty,
    bool? uploadingVideo,
    String? videoError,
    bool clearVideoError = false,
  }) =>
      VenueStudioState(
        uploadingVideo: uploadingVideo ?? this.uploadingVideo,
        videoError: clearVideoError ? null : videoError ?? this.videoError,
        showErrors: showErrors ?? this.showErrors,
        // Any change to the draft is unsaved until saved; loading and saving
        // say otherwise.
        dirty: dirty ?? (draft != null || this.dirty),
        draft: draft ?? this.draft,
        step: step ?? this.step,
        loading: loading ?? this.loading,
        loadFailed: loadFailed ?? this.loadFailed,
        saving: saving ?? this.saving,
        pendingPhotos: pendingPhotos ?? this.pendingPhotos,
        failedPhotos: failedPhotos ?? this.failedPhotos,
        error: clearError ? null : error ?? this.error,
        live: live ?? this.live,
        neighbours: neighbours ?? this.neighbours,
        policies: policies ?? this.policies,
        errorDetail: clearError ? null : errorDetail ?? this.errorDetail,
        countries: countries ?? this.countries,
        states: states ?? this.states,
        cities: cities ?? this.cities,
        districts: districts ?? this.districts,
        countryCode: countryCode ?? this.countryCode,
        stateCode: clearStateCode ? null : stateCode ?? this.stateCode,
        bookedDays: bookedDays ?? this.bookedDays,
        savedClosedDays: savedClosedDays ?? this.savedClosedDays,
        daysFailed: daysFailed ?? this.daysFailed,
        locating: locating ?? this.locating,
        locateProblem:
            clearLocateProblem ? null : locateProblem ?? this.locateProblem,
      );
}

/// Drives the venue studio: a new venue when [venueId] is null, otherwise the
/// saved venue loaded to edit.
class VenueStudioController extends Notifier<VenueStudioState> {
  VenueStudioController(this.venueId);

  final String? venueId;

  @override
  VenueStudioState build() {
    unawaited(Future.microtask(_load));
    return VenueStudioState(loading: venueId != null);
  }

  SpacesRepository get _repo => ref.read(spacesRepositoryProvider);

  Future<void> _load() async {
    // The map, policies and place lists are extras: the studio works without
    // them.
    unawaited(_loadNeighbours());
    unawaited(_loadPolicies());
    unawaited(_loadDays());
    final countries = _loadCountries();
    final id = venueId;
    if (id == null) return;
    try {
      final detail = await _repo.venueDetail(id);
      if (!ref.mounted) return;
      state = state.copyWith(
        draft: detail.draft,
        dirty: false,
        live: detail.isLive,
        loading: false,
      );
    } on Object {
      if (!ref.mounted) return;
      state = state.copyWith(loading: false, loadFailed: true);
      return;
    }
    await countries;
    if (!ref.mounted) return;
    await _matchSavedPlace();
  }

  Future<void> _loadCountries() async {
    try {
      final all = await _repo.countries();
      if (!ref.mounted) return;
      state = state.copyWith(countries: all);
    } on Object {
      // The country can still be typed by name.
    }
  }

  /// Finds the saved venue's country and state in the lists, so the dropdowns
  /// narrow down to its city.
  Future<void> _matchSavedPlace() async {
    final country = state.countries
        .where(
          (c) => c.name.toLowerCase() == state.draft.country.toLowerCase(),
        )
        .firstOrNull;
    if (country == null) return;
    state = state.copyWith(countryCode: country.code);
    await _loadStates(country.code, keepState: state.draft.state);
  }

  /// Loads a country's states and, when it has none or one is already chosen,
  /// its cities.
  Future<void> _loadStates(String countryCode, {String? keepState}) async {
    try {
      final states = await _repo.states(countryCode);
      if (!ref.mounted) return;
      final kept = states
          .where((s) => s.name.toLowerCase() == keepState?.toLowerCase())
          .firstOrNull;
      state = state.copyWith(
        states: states,
        stateCode: kept?.code,
        clearStateCode: kept == null,
      );
      if (states.isEmpty || kept != null) {
        await _loadCities(countryCode, kept?.code);
      }
    } on Object {
      if (!ref.mounted) return;
      state = state.copyWith(states: const <PlaceOption>[]);
      await _loadCities(countryCode, null);
    }
  }

  Future<void> _loadCities(String countryCode, String? stateCode) async {
    try {
      final all = await _repo.cities(countryCode, stateCode: stateCode);
      if (!ref.mounted) return;
      state = state.copyWith(cities: all);
      if (state.draft.city.isNotEmpty) await _loadDistricts();
    } on Object {
      if (!ref.mounted) return;
      state = state.copyWith(cities: const <String>[]);
    }
  }

  /// Loads the barangays of the chosen city, for a Philippine venue. Other
  /// countries have no list, and the barangay stays a free text field.
  Future<void> _loadDistricts() async {
    final code = state.countryCode;
    final stateCode = state.stateCode;
    final city = state.draft.city;
    if (code == null ||
        stateCode == null ||
        city.isEmpty ||
        code.toUpperCase() != 'PH') {
      state = state.copyWith(districts: const <String>[]);
      return;
    }
    try {
      final all = await _repo.barangays(code, stateCode, city);
      if (!ref.mounted || state.draft.city != city) return;
      state = state.copyWith(districts: all);
    } on Object {
      if (!ref.mounted) return;
      state = state.copyWith(districts: const <String>[]);
    }
  }

  /// Chooses a country: the state and city start over.
  Future<void> pickCountry(PlaceOption country) async {
    state = state.copyWith(
      draft: state.draft.copyWith(
        country: country.name,
        state: '',
        district: '',
        city: '',
      ),
      countryCode: country.code,
      clearStateCode: true,
      states: const <PlaceOption>[],
      cities: const <String>[],
      districts: const <String>[],
      clearError: true,
    );
    await _loadStates(country.code);
  }

  Future<void> pickState(PlaceOption chosen) async {
    state = state.copyWith(
      draft: state.draft.copyWith(state: chosen.name, city: '', district: ''),
      stateCode: chosen.code,
      cities: const <String>[],
      districts: const <String>[],
      clearError: true,
    );
    final code = state.countryCode;
    if (code != null) await _loadCities(code, chosen.code);
  }

  /// Chooses a city: the barangay starts over.
  void pickCity(String city) {
    if (city == state.draft.city) return;
    state = state.copyWith(
      draft: state.draft.copyWith(city: city, district: ''),
      districts: const <String>[],
      clearError: true,
    );
    unawaited(_loadDistricts());
  }

  void pickDistrict(String district) =>
      edit((d) => d.copyWith(district: district));

  /// Puts the pin where the phone is and fills in the town and country.
  Future<void> useMyLocation() async {
    if (state.locating) return;
    state = state.copyWith(locating: true, clearLocateProblem: true);
    final locator = ref.read(deviceLocatorProvider);
    final found = await locator.locate();
    if (!ref.mounted) return;
    if (!found.isOk) {
      state = state.copyWith(
        locating: false,
        locateProblem: switch (found.outcome) {
          LocateOutcome.denied => 'denied',
          LocateOutcome.serviceOff => 'off',
          _ => 'failed',
        },
      );
      return;
    }
    final here = (lat: found.lat!, lng: found.lng!);
    state = state.copyWith(draft: state.draft.copyWith(center: here));

    final place = await locator.placeAt(here.lat, here.lng);
    if (!ref.mounted) return;
    final code = place.countryCode?.toUpperCase();
    final country = code == null
        ? null
        : state.countries
            .where((c) => c.code.toUpperCase() == code)
            .firstOrNull;
    if (country != null && country.code != state.countryCode) {
      await pickCountry(country);
      if (!ref.mounted) return;
    }
    if (place.city != null) pickCity(place.city!);
    state = state.copyWith(locating: false);
  }

  Future<void> _loadNeighbours() async {
    try {
      final all = await _repo.neighbourBoundaries(excludeId: venueId);
      if (!ref.mounted) return;
      state = state.copyWith(neighbours: all);
    } on Object {
      // The API still refuses an overlap when the host saves.
    }
  }

  Future<void> _loadPolicies() async {
    try {
      final all = await _repo.cancellationPolicies();
      if (!ref.mounted) return;
      state = state.copyWith(policies: all);
    } on Object {
      // Optional.
    }
  }

  /// A saved venue's booked and closed days, for its Availability step.
  Future<void> _loadDays() async {
    final id = venueId;
    if (id == null) return;
    try {
      final days = await _repo.venueDays(id, _today());
      if (!ref.mounted) return;
      state = state.copyWith(
        bookedDays: days.booked,
        savedClosedDays: days.closed,
      );
    } on Object {
      // The calendar shows every day open; closing one still works.
    }
  }

  static DateTime _today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  /// Closes [day], or opens it again (mobile#506). A new venue keeps it in
  /// the draft, sent when the venue is saved; a saved venue changes at once,
  /// as the web's calendar does, so saving never replaces its closed days.
  /// A past or booked day is left as it is.
  Future<void> toggleDay(DateTime day) async {
    final d = DateTime(day.year, day.month, day.day);
    if (d.isBefore(_today()) || state.bookedDays.contains(d)) return;
    final id = venueId;
    if (id == null) {
      final now = state.draft.closedDays;
      edit(
        (x) => x.copyWith(
          closedDays: now.contains(d)
              ? [
                  for (final c in now)
                    if (c != d) c,
                ]
              : ([...now, d]..sort()),
        ),
      );
      return;
    }
    final closing = !state.savedClosedDays.contains(d);
    final before = state.savedClosedDays;
    state = state.copyWith(
      savedClosedDays: closing ? {...before, d} : ({...before}..remove(d)),
      daysFailed: false,
    );
    try {
      if (closing) {
        await _repo.blockDay(id, d);
      } else {
        await _repo.unblockDay(id, d);
      }
    } on Object {
      if (!ref.mounted) return;
      state = state.copyWith(savedClosedDays: before, daysFailed: true);
    }
  }

  void edit(VenueDraft Function(VenueDraft draft) change) {
    state = state.copyWith(draft: change(state.draft), clearError: true);
  }

  /// Moves to [step]. Going back is always free. Going forward stops at the
  /// first step that is not complete and flags what it lacks; "Save as draft"
  /// is not held back by any of this.
  void goTo(StudioStep step) {
    final from = state.step.index;
    if (step.index > from) {
      for (var i = from; i < step.index; i++) {
        final s = StudioStep.values[i];
        if (state.missingIn(s).isNotEmpty) {
          state = state.copyWith(step: s, showErrors: true);
          return;
        }
      }
    }
    state = state.copyWith(step: step, showErrors: false);
  }

  void next() {
    final i = state.step.index;
    if (i < StudioStep.values.length - 1) {
      goTo(StudioStep.values[i + 1]);
    }
  }

  void back() {
    final i = state.step.index;
    if (i > 0) goTo(StudioStep.values[i - 1]);
  }

  /// The most photos a venue keeps (the API refuses a sixth).
  static const maxPhotos = 5;

  /// How many more photos can be chosen now.
  int get photoRoom =>
      maxPhotos - state.draft.photos.length - state.pendingPhotos.length;

  /// Uploads a photo and adds it, up to five.
  Future<void> addPhoto(PickedPhoto photo) => addPhotos([photo]);

  /// Uploads several photos chosen at once (mobile#499), in the order chosen
  /// so the first stays the cover, and adds each as it lands. One that fails
  /// is left out and said; the rest still go in. Up to five in all.
  Future<void> addPhotos(List<PickedPhoto> photos) async {
    final batch = photos.take(photoRoom).toList();
    if (batch.isEmpty) return;
    state = state.copyWith(
      pendingPhotos: [...state.pendingPhotos, ...batch],
      failedPhotos: 0,
      clearError: true,
    );
    var failed = 0;
    String? why;
    for (final photo in batch) {
      try {
        final uploaded = await _repo.uploadVenuePhoto(photo);
        if (!ref.mounted) return;
        state = state.copyWith(
          pendingPhotos: _without(photo),
          draft: state.draft.copyWith(
            photos: [...state.draft.photos, uploaded],
          ),
        );
      } on Object catch (e) {
        // Say why when the server did: a storage problem looks the same as a
        // bad photo otherwise.
        if (!ref.mounted) return;
        failed++;
        why ??= e is AppException ? e.message : null;
        state = state.copyWith(pendingPhotos: _without(photo));
      }
    }
    if (failed > 0) {
      state = state.copyWith(
        error: 'photo',
        errorDetail: why,
        failedPhotos: failed,
      );
    }
  }

  List<PickedPhoto> _without(PickedPhoto photo) => [
        for (final p in state.pendingPhotos)
          if (!identical(p, photo)) p,
      ];

  void removePhoto(String fileId) {
    edit(
      (d) => d.copyWith(
        photos: [
          for (final p in d.photos)
            if (p.fileId != fileId) p,
        ],
      ),
    );
  }

  /// Uploads the venue's video and shows it, in place of any before it.
  Future<void> addVideo(PickedMedia video) async {
    if (state.uploadingVideo) return;
    state = state.copyWith(uploadingVideo: true, clearVideoError: true);
    try {
      final uploaded = await _repo.uploadVideo(video);
      if (!ref.mounted) return;
      state = state.copyWith(
        uploadingVideo: false,
        draft: state.draft.copyWith(video: uploaded),
      );
    } on Object catch (e) {
      if (!ref.mounted) return;
      state = state.copyWith(
        uploadingVideo: false,
        videoError: e is AppException ? e.message : '',
      );
    }
  }

  /// The chosen video was too big to send.
  void videoTooLarge() => state = state.copyWith(videoError: 'large');

  void removeVideo() => edit((d) => d.copyWith(clearVideo: true));

  /// Saves the venue. [submit] sends a new or draft venue for review; a live
  /// venue just keeps its changes. Returns whether it worked.
  Future<bool> save({required bool submit}) async {
    if (state.saving) return false;
    if (submit && !state.canSubmit) return false;
    state = state.copyWith(saving: true, clearError: true);
    try {
      final id = venueId;
      if (id == null) {
        await _repo.createVenue(state.draft, submit: submit);
      } else {
        await _repo.updateVenue(
          id,
          state.draft,
          live: state.live,
          submit: submit,
        );
      }
      // It was saved even if the screen has gone.
      if (!ref.mounted) return true;
      state = state.copyWith(saving: false, dirty: false);
      return true;
    } on Object catch (e) {
      if (!ref.mounted) return false;
      state = state.copyWith(
        saving: false,
        error: '$e'.contains('overlaps') || '$e'.contains('409')
            ? 'overlap'
            : 'save',
      );
      return false;
    }
  }
}

// The family type is not exported by flutter_riverpod, so it is inferred.
// ignore: specify_nonobvious_property_types
final venueStudioProvider = NotifierProvider.autoDispose
    .family<VenueStudioController, VenueStudioState, String?>(
  VenueStudioController.new,
);
