import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/services/storage_service.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/republic/data/compose_draft.dart';
import 'package:flutter_template/features/republic/data/media_picker.dart';
import 'package:flutter_template/features/republic/data/republic_repository.dart';
import 'package:flutter_template/features/republic/domain/new_post.dart';
import 'package:flutter_template/features/republic/domain/post.dart';
import 'package:flutter_template/features/republic/presentation/widgets/post_card.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/location/device_locator.dart';
import 'package:flutter_template/shared/places/places_repository.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// Writing a post: the words, photos, who can see it, and, for a poll or a
/// venue spotlight, what goes with it. Pops the new post's id once it is
/// posted (empty if it came back without one).
class ComposePostPage extends ConsumerStatefulWidget {
  const ComposePostPage({this.startWithVideo = false, super.key});

  /// Opens the video picker at once, for "post a video" from the Videos view.
  final bool startWithVideo;

  @override
  ConsumerState<ComposePostPage> createState() => _ComposePostPageState();
}

class _ComposePostPageState extends ConsumerState<ComposePostPage> {
  /// A Foxer's post takes this many photos, and a video too. Anyone else's
  /// takes up to [_citizenPhotos] photos, or one video (api#882).
  static const _foxerPhotos = 10;
  static const _citizenPhotos = 4;

  /// Whether the author posts with a Foxer's allowance. Not known yet, they
  /// get it: the server has the last word.
  bool get _fullAllowance =>
      ref.read(authControllerProvider).user?.hasFullPostAllowance ?? true;

  int get _maxPhotos => _fullAllowance ? _foxerPhotos : _citizenPhotos;

  final _text = TextEditingController();
  final _options = [TextEditingController(), TextEditingController()];

  ComposeType _type = ComposeType.story;
  PostVisibility _visibility = PostVisibility.public;
  final _photos = <PickedMedia>[];
  PickedMedia? _video;

  /// How much of the video has gone, 0 to 1, while it uploads.
  double? _videoProgress;
  String? _venueId;
  bool _posting = false;

  /// Where the video was taken, for one no venue says the place of
  /// (api#646); null until the province and city are picked.
  NewPostPlace? _place;

  /// The Posting bar (mobile#497): how far, 0 to 1, or null while there is
  /// nothing to measure; then a moment of "Posted", or that it failed.
  double? _postProgress;
  bool _posted = false;
  bool _postFailed = false;

  /// How long "Posted" shows before the screen closes.
  static const _postedPause = Duration(milliseconds: 600);

  String? _mention;
  List<MentionCandidate> _candidates = const [];
  Timer? _mentionTimer;

  ComposeDraftStore? _store;
  Timer? _draftTimer;

  /// Shows the "Draft restored" banner until it is closed or posted.
  bool _draftRestored = false;

  @override
  void initState() {
    super.initState();
    if (widget.startWithVideo) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_addVideo());
      });
    }
    final userId = ref.read(authControllerProvider).user?.id;
    if (userId == null) return;
    try {
      _store = ComposeDraftStore(ref.read(sharedPreferencesProvider), userId);
    } on Object {
      return; // No storage: the composer works, it just keeps no draft.
    }
    final draft = _store!.read();
    if (draft == null) return;
    _text.text = draft.text;
    for (var i = 0; i < _options.length && i < draft.options.length; i++) {
      _options[i].text = draft.options[i];
    }
    if (draft.poll) _type = ComposeType.poll;
    _draftRestored = true;
  }

  ComposeDraft get _draft => ComposeDraft(
        text: _text.text,
        options: [for (final o in _options) o.text],
        poll: _type == ComposeType.poll,
      );

  /// Keeps what is typed a moment after the typing stops.
  void _keepDraft() {
    _draftTimer?.cancel();
    _draftTimer = Timer(
      const Duration(milliseconds: 500),
      () => unawaited(_store?.write(_draft) ?? Future<void>.value()),
    );
  }

  @override
  void dispose() {
    // Leaving mid-sentence: keep it now, not after the pause.
    if (_draftTimer?.isActive ?? false) {
      _draftTimer!.cancel();
      unawaited(_store?.write(_draft) ?? Future<void>.value());
    }
    _mentionTimer?.cancel();
    _text.dispose();
    for (final o in _options) {
      o.dispose();
    }
    super.dispose();
  }

  RepublicRepository get _repo => ref.read(republicRepositoryProvider);

  List<String> get _pollOptions => [
        for (final o in _options)
          if (o.text.trim().isNotEmpty) o.text.trim(),
      ];

  bool get _pollValid {
    if (_type != ComposeType.poll) return true;
    final options = _pollOptions;
    return options.length >= 2 &&
        {for (final o in options) o.toLowerCase()}.length == options.length;
  }

  /// A video needs a place unless the venue it spotlights gives one.
  bool get _needsPlace =>
      _video != null &&
      !(_type == ComposeType.venueSpotlight && _venueId != null);

  bool get _canPost =>
      !_posting &&
      (_text.text.trim().isNotEmpty || _photos.isNotEmpty || _video != null) &&
      _pollValid &&
      (_type != ComposeType.venueSpotlight || _venueId != null) &&
      (!_needsPlace || _place != null);

  void _onChanged(String value) {
    _keepDraft();
    final cursor = _text.selection.baseOffset;
    final before = cursor < 0 ? value : value.substring(0, cursor);
    final query = mentionQueryAt(before);
    _mentionTimer?.cancel();
    if (query == null) {
      setState(() {
        _mention = null;
        _candidates = const [];
      });
      return;
    }
    setState(() => _mention = query);
    _mentionTimer = Timer(const Duration(milliseconds: 200), () async {
      try {
        final found = await _repo.mentionCandidates(query);
        if (mounted && _mention == query) setState(() => _candidates = found);
      } on Object {
        if (mounted) setState(() => _candidates = const []);
      }
    });
  }

  void _insertMention(MentionCandidate c) {
    final cursor = _text.selection.baseOffset.clamp(0, _text.text.length);
    final before = _text.text.substring(0, cursor);
    final after = _text.text.substring(cursor);
    final replaced = before.replaceFirst(RegExp(r'@[A-Za-z0-9_]{0,32}$'), '');
    final inserted = '$replaced@${c.handle} ';
    _text.value = TextEditingValue(
      text: inserted + after,
      selection: TextSelection.collapsed(offset: inserted.length),
    );
    setState(() {
      _mention = null;
      _candidates = const [];
    });
  }

  Future<void> _addPhotos() async {
    final room = _maxPhotos - _photos.length;
    if (room <= 0) return;
    final picked = await ref.read(mediaPickerProvider).pickMany(room);
    if (picked.isEmpty || !mounted) return;
    setState(() => _photos.addAll(picked.take(room)));
  }

  Future<void> _addVideo() async {
    final l10n = context.l10n;
    try {
      final picked = await ref.read(mediaPickerProvider).pickVideo();
      if (picked == null || !mounted) return;
      setState(() => _video = picked);
    } on MediaTooLarge {
      if (mounted) showTopToast(context, l10n.republicVideoTooLarge);
    }
  }

  /// Share of the Posting bar the uploads fill; the rest is the post itself.
  static const _uploadShare = 0.95;

  Future<void> _post() async {
    final l10n = context.l10n;
    if (!_canPost) return;
    final video = _video;
    final media = [..._photos, if (video != null) video];
    // Every file's size, so the bar moves with the bytes sent (mobile#497).
    final total = media.fold<int>(0, (sum, m) => sum + m.bytes.length);
    var done = 0;
    setState(() {
      _posting = true;
      _posted = false;
      _postFailed = false;
      // Text alone has nothing to measure: the bar runs until it is posted.
      _postProgress = total == 0 ? null : 0;
    });
    void report(double sent) {
      if (!mounted || total == 0) return;
      setState(
        () => _postProgress =
            _uploadShare * ((done + sent) / total).clamp(0.0, 1.0),
      );
    }

    try {
      final urls = <String>[];
      for (final file in media) {
        final isVideo = identical(file, video);
        if (isVideo) setState(() => _videoProgress = 0);
        urls.add(
          await _repo.uploadMedia(
            file,
            onProgress: (sent, of) {
              if (!mounted || of <= 0) return;
              final share = sent / of;
              if (isVideo) setState(() => _videoProgress = share);
              report(share * file.bytes.length);
            },
          ),
        );
        done += file.bytes.length;
        report(0);
      }
      final id = await _repo.createPost(
        NewPost(
          type: _type,
          content: _text.text,
          mediaUrls: urls,
          visibility: _visibility,
          venueId: _type == ComposeType.venueSpotlight ? _venueId : null,
          pollOptions: _pollOptions,
          location: _needsPlace ? _place : null,
        ),
      );
      await _store?.clear();
      if (!mounted) return;
      // Full, and "Posted" for a moment, so the person sees it went.
      setState(() {
        _postProgress = 1;
        _posted = true;
      });
      await Future<void>.delayed(_postedPause);
      // The new post's id, or empty when the answer had none.
      if (mounted) Navigator.pop(context, id ?? '');
    } on Object catch (e) {
      if (mounted) {
        setState(() {
          _posting = false;
          _videoProgress = null;
          _postProgress = null;
          _postFailed = true;
        });
        showTopToast(
          context,
          e is AppException ? e.message : l10n.republicPostFailed,
        );
      }
    }
  }

  String _typeLabel(AppLocalizations l10n, ComposeType t) => switch (t) {
        ComposeType.story => l10n.republicTypeStory,
        ComposeType.poll => l10n.republicTypePoll,
        ComposeType.venueSpotlight => l10n.republicTypeVenue,
      };

  String _visibilityLabel(AppLocalizations l10n, PostVisibility v) =>
      switch (v) {
        PostVisibility.public => l10n.republicVisibilityPublic,
        PostVisibility.followers => l10n.republicVisibilityFollowers,
        PostVisibility.onlyMe => l10n.republicVisibilityOnlyMe,
      };

  /// The Post button's words: Post, then how far it has got, then Posted.
  String _postLabel(AppLocalizations l10n) {
    if (!_posting) return l10n.republicPost;
    if (_posted) return l10n.republicPosted;
    final progress = _postProgress;
    return progress == null
        ? l10n.republicPosting
        : l10n.republicPostingPercent((progress * 100).round());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final user = ref.watch(authControllerProvider).user;
    final full = user?.hasFullPostAllowance ?? true;
    final maxPhotos = full ? _foxerPhotos : _citizenPhotos;
    final types = [
      ComposeType.story,
      ComposeType.poll,
      if (user?.hasRole('venueFoxer') ?? false) ComposeType.venueSpotlight,
    ];
    final typeIndex = types.indexOf(_type).clamp(0, types.length - 1);

    return Scaffold(
      backgroundColor: fox.surface,
      appBar: AppBar(
        backgroundColor: fox.surface,
        leading: Center(
          child: FoxIconButton(
            icon: Icons.close_rounded,
            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            size: 40,
            onPressed: _posting ? null : () => Navigator.pop(context),
          ),
        ),
        title: Text(
          l10n.republicCompose,
          style: AppTypography.sheetTitle(color: fox.ink),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: FoxButton(
                key: const Key('compose-post'),
                label: _postLabel(l10n),
                height: 36,
                onPressed: _canPost ? _post : null,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                if (_draftRestored && !_posting)
                  _DraftBanner(
                    onClose: () => setState(() => _draftRestored = false),
                  ),
                if (_posting || _postFailed)
                  _PostingBar(
                    progress: _postProgress,
                    posted: _posted,
                    failed: _postFailed,
                  ),
                if (types.length > 1) ...[
                  SegmentedControl(
                    labels: [for (final t in types) _typeLabel(l10n, t)],
                    selected: typeIndex,
                    onChanged: (i) {
                      if (_posting) return;
                      setState(() => _type = types[i]);
                      _keepDraft();
                    },
                  ),
                  const SizedBox(height: 16),
                ],
                Row(
                  children: [
                    AuthorAvatar(
                      author: PostAuthor(
                        id: user?.id ?? '',
                        name: user?.name ?? '',
                        imageUrl: user?.imageUrl,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user?.name ?? '',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.body(
                              weight: FontWeight.w700,
                              color: fox.ink,
                            ),
                          ),
                          const SizedBox(height: 4),
                          _VisibilityChip(
                            value: _visibility,
                            label: _visibilityLabel,
                            onChanged: _posting
                                ? null
                                : (v) => setState(() => _visibility = v),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (_type == ComposeType.venueSpotlight) ...[
                  const SizedBox(height: 12),
                  _VenuePicker(
                    userId: user?.id,
                    value: _venueId,
                    onChanged: (id) => setState(() => _venueId = id),
                  ),
                ],
                if (_needsPlace) ...[
                  const SizedBox(height: 12),
                  _VideoPlaceFields(
                    enabled: !_posting,
                    onChanged: (place) => setState(() => _place = place),
                  ),
                ],
                const SizedBox(height: 8),
                TextField(
                  controller: _text,
                  enabled: !_posting,
                  maxLines: null,
                  minLines: 5,
                  maxLength: 5000,
                  onChanged: _onChanged,
                  style: AppTypography.body(size: 16, color: fox.ink),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    filled: false,
                    contentPadding: EdgeInsets.zero,
                    hintText: _type == ComposeType.poll
                        ? l10n.republicPollHint
                        : l10n.republicComposeHint,
                  ),
                ),
                if (_mention != null && _candidates.isNotEmpty)
                  Material(
                    color: fox.surface,
                    clipBehavior: Clip.antiAlias,
                    shape: RoundedRectangleBorder(
                      borderRadius: AppRadius.brTile,
                      side: BorderSide(color: fox.line),
                    ),
                    child: Column(
                      children: [
                        for (final c in _candidates.take(5))
                          ListTile(
                            dense: true,
                            leading: AuthorAvatar(
                              author: PostAuthor(
                                id: c.id,
                                name: c.name,
                                imageUrl: c.imageUrl,
                              ),
                              size: 28,
                            ),
                            title: Text(c.name),
                            subtitle: c.username == null
                                ? null
                                : Text('@${c.username}'),
                            onTap: () => _insertMention(c),
                          ),
                      ],
                    ),
                  ),
                if (_type == ComposeType.poll) ...[
                  for (var i = 0; i < _options.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _options[i],
                              enabled: !_posting,
                              maxLength: 120,
                              buildCounter: (
                                _, {
                                required currentLength,
                                required isFocused,
                                maxLength,
                              }) =>
                                  null,
                              onChanged: (_) {
                                setState(() {});
                                _keepDraft();
                              },
                              decoration: InputDecoration(
                                hintText: l10n.republicPollOption(i + 1),
                                prefixIcon: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Text(
                                    '${i + 1}',
                                    style: AppTypography.body(
                                      weight: FontWeight.w700,
                                      color: fox.muted,
                                    ),
                                  ),
                                ),
                                prefixIconConstraints:
                                    const BoxConstraints(minWidth: 36),
                              ),
                            ),
                          ),
                          if (_options.length > 2)
                            IconButton(
                              tooltip: MaterialLocalizations.of(context)
                                  .deleteButtonTooltip,
                              onPressed: () => setState(() {
                                _options.removeAt(i).dispose();
                              }),
                              icon: Icon(
                                Icons.close_rounded,
                                size: 18,
                                color: fox.muted,
                              ),
                            ),
                        ],
                      ),
                    ),
                  if (_options.length < 10)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        style: TextButton.styleFrom(
                          foregroundColor: fox.primaryText,
                        ),
                        onPressed: () => setState(
                          () => _options.add(TextEditingController()),
                        ),
                        icon: const Icon(Icons.add_rounded),
                        label: Text(l10n.republicAddOption),
                      ),
                    ),
                  if (_pollOptions.length < 2)
                    Text(
                      l10n.republicComposeNeedTwo,
                      style: AppTypography.body(size: 12, color: fox.muted),
                    ),
                ],
                if (_photos.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 88,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _photos.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (context, i) => Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(AppRadius.xs),
                            child: Image.memory(
                              _photos[i].bytes,
                              width: 88,
                              height: 88,
                              fit: BoxFit.cover,
                              cacheWidth: 264,
                            ),
                          ),
                          if (!_posting)
                            Positioned(
                              top: 2,
                              right: 2,
                              child: GestureDetector(
                                onTap: () =>
                                    setState(() => _photos.removeAt(i)),
                                child: CircleAvatar(
                                  radius: 11,
                                  backgroundColor: fox.scrim,
                                  foregroundColor: fox.onMedia,
                                  child: const Icon(
                                    Icons.close_rounded,
                                    size: 14,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          _ComposeTray(
            video: _video,
            videoProgress: _videoProgress,
            onRemoveVideo:
                _posting ? null : () => setState(() => _video = null),
            photoCount: _photos.length,
            maxPhotos: maxPhotos,
            // Anyone but a Foxer posts photos or a video, not both.
            limitNote:
                full ? null : l10n.republicComposeCitizenLimit(maxPhotos),
            onPhotos: _posting ||
                    _photos.length >= maxPhotos ||
                    (!full && _video != null)
                ? null
                : _addPhotos,
            onVideo: _posting || _video != null || (!full && _photos.isNotEmpty)
                ? null
                : _addVideo,
          ),
        ],
      ),
    );
  }
}

/// Where a video was taken: the province, then a city of it, picked from the
/// same lists as a Place (the Philippines, for now). Starts from the phone's
/// position when that is already allowed, never opening a permission prompt.
class _VideoPlaceFields extends ConsumerStatefulWidget {
  const _VideoPlaceFields({required this.enabled, required this.onChanged});

  final bool enabled;

  /// The place once a province and a city are picked, null before or after
  /// either is cleared.
  final ValueChanged<NewPostPlace?> onChanged;

  @override
  ConsumerState<_VideoPlaceFields> createState() => _VideoPlaceFieldsState();
}

class _VideoPlaceFieldsState extends ConsumerState<_VideoPlaceFields> {
  Province? _province;
  String _city = '';
  List<String> _cities = const [];
  bool _loadingCities = false;
  bool _citiesFailed = false;

  @override
  void initState() {
    super.initState();
    unawaited(_guess());
  }

  /// The place once a province and a city are picked.
  NewPostPlace? get _place => _province == null || _city.isEmpty
      ? null
      : NewPostPlace(
          city: _city,
          province: _province!.name,
          country: placeCountryCode,
        );

  void _report() => widget.onChanged(_place);

  /// Loads the cities of [p]; [city] is picked at once when it is among them.
  Future<void> _pickProvince(Province p, {String? city}) async {
    setState(() {
      _province = p;
      _city = '';
      _cities = const [];
      _loadingCities = true;
      _citiesFailed = false;
    });
    _report();
    List<String>? cities;
    try {
      cities = await ref.read(placesRepositoryProvider).cities(p.code);
    } on Object {
      // Shown with a retry, never as an empty list of cities.
      cities = null;
    }
    if (!mounted || _province != p) return;
    final match = city == null
        ? null
        : cities?.where((c) => c.toLowerCase() == city.toLowerCase());
    setState(() {
      _cities = cities ?? const [];
      _citiesFailed = cities == null;
      _loadingCities = false;
      _city = match?.firstOrNull ?? '';
    });
    _report();
  }

  /// Guesses the place from the phone, for a person in the Philippines.
  Future<void> _guess() async {
    final locator = ref.read(deviceLocatorProvider);
    final found = await locator.locate(prompt: false);
    if (!found.isOk || !mounted) return;
    final place = await locator.placeAt(found.lat!, found.lng!);
    final name = place.province?.toLowerCase();
    if (!mounted ||
        _province != null ||
        name == null ||
        place.countryCode != placeCountryCode) {
      return;
    }
    final List<Province> provinces;
    try {
      provinces = await ref.read(provincesProvider.future);
    } on Object {
      return;
    }
    final match = provinces.where((p) => p.name.toLowerCase() == name);
    if (!mounted || _province != null || match.isEmpty) return;
    await _pickProvince(match.first, city: place.city);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final provinces = ref.watch(provincesProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.republicComposeWhere,
          style: AppTypography.body(weight: FontWeight.w700, color: fox.ink),
        ),
        const SizedBox(height: 8),
        provinces.when(
          loading: () => const LinearProgressIndicator(),
          error: (_, __) => Row(
            children: [
              Expanded(
                child: Text(
                  l10n.placeProvincesFailed,
                  style: AppTypography.body(size: 13),
                ),
              ),
              TextButton(
                onPressed: () => ref.invalidate(provincesProvider),
                child: Text(l10n.retry),
              ),
            ],
          ),
          data: (list) => _PlaceMenu(
            label: l10n.placeProvince,
            value: _province?.name ?? '',
            options: [for (final p in list) p.name],
            enabled: widget.enabled,
            onPicked: (name) => unawaited(
              _pickProvince(list.firstWhere((p) => p.name == name)),
            ),
          ),
        ),
        if (_loadingCities)
          const LinearProgressIndicator()
        else if (_citiesFailed && _province != null)
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.placeCitiesFailed,
                  style: AppTypography.body(size: 13),
                ),
              ),
              TextButton(
                onPressed: () => unawaited(_pickProvince(_province!)),
                child: Text(l10n.retry),
              ),
            ],
          )
        else if (_province != null)
          _PlaceMenu(
            label: l10n.placeCity,
            value: _city,
            options: _cities,
            enabled: widget.enabled,
            onPicked: (c) {
              setState(() => _city = c);
              _report();
            },
          ),
        if (_place == null)
          Text(
            l10n.republicComposeWhereRequired,
            style: AppTypography.body(size: 12, color: fox.muted),
          ),
      ],
    );
  }
}

/// A dropdown you can type into to narrow a long list.
class _PlaceMenu extends StatelessWidget {
  const _PlaceMenu({
    required this.label,
    required this.value,
    required this.options,
    required this.enabled,
    required this.onPicked,
  });

  final String label;
  final String value;
  final List<String> options;
  final bool enabled;
  final ValueChanged<String> onPicked;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: DropdownMenu<String>(
          key: ValueKey('$label|$value|${options.length}'),
          label: Text(label),
          enabled: enabled,
          initialSelection: options.contains(value) ? value : null,
          expandedInsets: EdgeInsets.zero,
          enableFilter: true,
          requestFocusOnTap: true,
          menuHeight: 280,
          dropdownMenuEntries: [
            for (final o in options) DropdownMenuEntry(value: o, label: o),
          ],
          onSelected: (v) {
            if (v != null) onPicked(v);
          },
        ),
      );
}

/// "Draft restored", in the success colours, with a close button.
class _DraftBanner extends StatelessWidget {
  const _DraftBanner({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final colors = fox.statusLive;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.only(left: 12),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: AppRadius.brTile,
      ),
      child: Row(
        children: [
          Icon(Icons.check_circle_rounded, size: 18, color: colors.foreground),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              context.l10n.republicDraftRestored,
              style: AppTypography.body(
                size: 13,
                weight: FontWeight.w600,
                color: colors.foreground,
              ),
            ),
          ),
          IconButton(
            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            onPressed: onClose,
            icon: Icon(Icons.close_rounded, size: 16, color: colors.foreground),
          ),
        ],
      ),
    );
  }
}

/// Who can see the post, as a "🌐 Public ▾" chip with a menu.
class _VisibilityChip extends StatelessWidget {
  const _VisibilityChip({
    required this.value,
    required this.label,
    required this.onChanged,
  });

  final PostVisibility value;
  final String Function(AppLocalizations, PostVisibility) label;
  final ValueChanged<PostVisibility>? onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    return PopupMenuButton<PostVisibility>(
      tooltip: l10n.republicVisibility,
      enabled: onChanged != null,
      initialValue: value,
      onSelected: onChanged,
      itemBuilder: (_) => [
        for (final v in PostVisibility.values)
          PopupMenuItem(value: v, child: Text(label(l10n, v))),
      ],
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 4, 6, 4),
        decoration: BoxDecoration(
          color: fox.chip,
          borderRadius: AppRadius.brPill,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              switch (value) {
                PostVisibility.public => Icons.public_rounded,
                PostVisibility.followers => Icons.group_outlined,
                PostVisibility.onlyMe => Icons.lock_outline,
              },
              size: 14,
              color: fox.ink,
            ),
            const SizedBox(width: 4),
            Text(
              label(l10n, value),
              style: AppTypography.body(
                size: 12,
                weight: FontWeight.w600,
                color: fox.ink,
              ),
            ),
            Icon(Icons.arrow_drop_down_rounded, size: 18, color: fox.ink),
          ],
        ),
      ),
    );
  }
}

/// The tray under the form: the video being added, the Photos and Video
/// buttons, and what a video may be.
class _ComposeTray extends StatelessWidget {
  const _ComposeTray({
    required this.video,
    required this.videoProgress,
    required this.onRemoveVideo,
    required this.photoCount,
    required this.maxPhotos,
    required this.onPhotos,
    required this.onVideo,
    this.limitNote,
  });

  final PickedMedia? video;
  final double? videoProgress;
  final VoidCallback? onRemoveVideo;
  final int photoCount;
  final int maxPhotos;
  final VoidCallback? onPhotos;
  final VoidCallback? onVideo;

  /// What a post may hold, for anyone without a Foxer's allowance.
  final String? limitNote;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final v = video;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: fox.surface,
        border: Border(top: BorderSide(color: fox.line)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (v != null) ...[
                _VideoTile(
                  video: v,
                  progress: videoProgress,
                  onRemove: onRemoveVideo,
                ),
                const SizedBox(height: 10),
              ],
              // Side by side when they fit; with large text Video moves
              // under Photos, so the photo count is never cut off.
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FoxButton(
                    key: const Key('compose-photos'),
                    label: l10n.republicComposePhotos(photoCount, maxPhotos),
                    icon: Icons.photo_library_outlined,
                    variant: FoxButtonVariant.secondary,
                    height: 40,
                    onPressed: onPhotos,
                  ),
                  FoxButton(
                    key: const Key('compose-video'),
                    label: l10n.republicComposeVideo,
                    icon: Icons.videocam_outlined,
                    variant: FoxButtonVariant.secondary,
                    height: 40,
                    onPressed: onVideo,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (limitNote != null)
                Text(
                  limitNote!,
                  style: AppTypography.body(size: 12, color: fox.ink),
                ),
              Text(
                l10n.republicComposeTrayNote,
                style: AppTypography.body(size: 12, color: fox.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The video chosen for a post: its name and size, and how far it has got
/// while it uploads.
class _VideoTile extends StatelessWidget {
  const _VideoTile({
    required this.video,
    required this.progress,
    required this.onRemove,
  });

  final PickedMedia video;
  final double? progress;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final mb = video.bytes.length / (1024 * 1024);
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 4, 10),
      decoration: BoxDecoration(
        color: fox.ground,
        borderRadius: AppRadius.brTile,
        border: Border.all(color: fox.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.movie_outlined, size: 24, color: fox.primaryText),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      video.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.body(
                        weight: FontWeight.w600,
                        color: fox.ink,
                      ),
                    ),
                    Text(
                      progress == null
                          ? l10n.republicVideoSize(mb.toStringAsFixed(1))
                          : l10n.republicVideoUploading(
                              (progress! * 100).round(),
                            ),
                      style: AppTypography.body(size: 12, color: fox.muted),
                    ),
                  ],
                ),
              ),
              if (onRemove != null)
                IconButton(
                  tooltip: l10n.republicRemoveVideo,
                  onPressed: onRemove,
                  icon: Icon(Icons.close_rounded, color: fox.muted),
                ),
            ],
          ),
          if (progress != null) ...[
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ClipRRect(
                borderRadius: AppRadius.brPill,
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 4,
                  color: fox.primary,
                  backgroundColor: fox.line,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// While posting, a thin bar that fills as the post's files upload (its
/// words are on the Post button); if it failed, that it failed
/// (mobile#497). As wide as the form, on any screen.
class _PostingBar extends StatelessWidget {
  const _PostingBar({
    required this.progress,
    required this.posted,
    required this.failed,
  });

  /// 0 to 1, or null while there is nothing to measure.
  final double? progress;
  final bool posted;
  final bool failed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final percent = progress == null ? null : (progress! * 100).round();
    final String label;
    if (failed) {
      label = l10n.republicPostFailed;
    } else if (posted) {
      label = l10n.republicPosted;
    } else if (percent != null) {
      label = l10n.republicPostingPercent(percent);
    } else {
      label = l10n.republicPosting;
    }
    if (failed) {
      return Semantics(
        liveRegion: true,
        label: label,
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: fox.surface,
            borderRadius: AppRadius.brTile,
            border: Border.all(color: fox.danger),
          ),
          child: Row(
            children: [
              Icon(Icons.error_outline_rounded, size: 18, color: fox.danger),
              const SizedBox(width: 8),
              Expanded(
                child: ExcludeSemantics(
                  child: Text(
                    label,
                    style: AppTypography.body(
                      size: 13,
                      weight: FontWeight.w600,
                      color: fox.danger,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }
    return Semantics(
      liveRegion: true,
      label: label,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: ClipRRect(
          borderRadius: AppRadius.brPill,
          child: LinearProgressIndicator(
            key: const Key('posting-progress'),
            value: progress,
            minHeight: 4,
            color: posted ? fox.success : fox.primary,
            backgroundColor: fox.line,
          ),
        ),
      ),
    );
  }
}

/// The person's venues, to choose the one a spotlight is about.
class _VenuePicker extends ConsumerWidget {
  const _VenuePicker({
    required this.userId,
    required this.value,
    required this.onChanged,
  });

  final String? userId;
  final String? value;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final id = userId;
    if (id == null) return const SizedBox.shrink();
    final venues = ref.watch(_myVenuesProvider(id));
    return venues.when(
      loading: () => const LinearProgressIndicator(minHeight: 2),
      error: (_, __) => Text(l10n.republicActionFailed),
      data: (list) => list.isEmpty
          ? Text(
              l10n.republicNoVenues,
              style: AppTypography.body(color: context.fox.muted),
            )
          : DropdownButtonFormField<String>(
              initialValue: value,
              isExpanded: true,
              hint: Text(l10n.republicChooseVenue),
              items: [
                for (final v in list)
                  DropdownMenuItem(value: v.id, child: Text(v.name)),
              ],
              onChanged: onChanged,
            ),
    );
  }
}

// The family type is long and adds nothing here, so it is left inferred.
// ignore: specify_nonobvious_property_types
final _myVenuesProvider =
    FutureProvider.autoDispose.family<List<VenueChoice>, String>(
  (ref, userId) => ref.watch(republicRepositoryProvider).myVenues(userId),
);
