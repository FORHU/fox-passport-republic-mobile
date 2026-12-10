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
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/colors.dart';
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

/// The words field has no outline, but rounded corners like the other fields.
final _roundedBorder = OutlineInputBorder(
  borderRadius: AppRadius.brMd,
  borderSide: BorderSide.none,
);

class _ComposePostPageState extends ConsumerState<ComposePostPage> {
  static const _maxPhotos = 10;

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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) showTopToast(context, context.l10n.republicDraftRestored);
    });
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

  bool get _canPost =>
      !_posting &&
      (_text.text.trim().isNotEmpty || _photos.isNotEmpty || _video != null) &&
      _pollValid &&
      (_type != ComposeType.venueSpotlight || _venueId != null);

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

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final user = ref.watch(authControllerProvider).user;
    final types = [
      ComposeType.story,
      ComposeType.poll,
      if (user?.hasRole('venueFoxer') ?? false) ComposeType.venueSpotlight,
    ];

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
          onPressed: _posting ? null : () => Navigator.pop(context),
          icon: const Icon(Icons.close_rounded),
        ),
        title: Text(l10n.republicCompose),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(0, 36),
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                ),
                onPressed: _canPost ? _post : null,
                child:
                    Text(_posting ? l10n.republicPosting : l10n.republicPost),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          if (_posting || _postFailed)
            _PostingBar(
              progress: _postProgress,
              posted: _posted,
              failed: _postFailed,
            ),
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
                      style: AppTypography.body(weight: FontWeight.w700),
                    ),
                    PopupMenuButton<PostVisibility>(
                      tooltip: l10n.republicVisibility,
                      initialValue: _visibility,
                      onSelected: (v) => setState(() => _visibility = v),
                      itemBuilder: (_) => [
                        for (final v in PostVisibility.values)
                          PopupMenuItem(
                            value: v,
                            child: Text(_visibilityLabel(l10n, v)),
                          ),
                      ],
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            switch (_visibility) {
                              PostVisibility.public => Icons.public_rounded,
                              PostVisibility.followers => Icons.group_outlined,
                              PostVisibility.onlyMe => Icons.lock_outline,
                            },
                            size: 14,
                            color: AppColors.textMuted,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _visibilityLabel(l10n, _visibility),
                            style: AppTypography.body(
                              size: 12,
                              color: AppColors.textMuted,
                            ),
                          ),
                          const Icon(
                            Icons.arrow_drop_down_rounded,
                            size: 18,
                            color: AppColors.textMuted,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (types.length > 1) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                for (final t in types)
                  ChoiceChip(
                    label: Text(_typeLabel(l10n, t)),
                    selected: _type == t,
                    onSelected: _posting
                        ? null
                        : (_) {
                            setState(() => _type = t);
                            _keepDraft();
                          },
                  ),
              ],
            ),
          ],
          if (_type == ComposeType.venueSpotlight) ...[
            const SizedBox(height: 12),
            _VenuePicker(
              userId: user?.id,
              value: _venueId,
              onChanged: (id) => setState(() => _venueId = id),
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
            decoration: InputDecoration(
              border: _roundedBorder,
              enabledBorder: _roundedBorder,
              focusedBorder: _roundedBorder,
              hintText: _type == ComposeType.poll
                  ? l10n.republicPollHint
                  : l10n.republicComposeHint,
            ),
          ),
          if (_mention != null && _candidates.isNotEmpty)
            Material(
              color: AppColors.surface,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: AppColors.border),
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
                      subtitle:
                          c.username == null ? null : Text('@${c.username}'),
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
                        icon: const Icon(Icons.close_rounded, size: 18),
                      ),
                  ],
                ),
              ),
            if (_options.length < 10)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => setState(
                    () => _options.add(TextEditingController()),
                  ),
                  icon: const Icon(Icons.add_rounded),
                  label: Text(l10n.republicAddOption),
                ),
              ),
          ],
          if (_photos.isNotEmpty) ...[
            const SizedBox(height: 8),
            SizedBox(
              height: 88,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _photos.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, i) => Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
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
                          onTap: () => setState(() => _photos.removeAt(i)),
                          child: CircleAvatar(
                            radius: 11,
                            backgroundColor: context.fox.scrim,
                            foregroundColor: context.fox.onMedia,
                            child: const Icon(Icons.close_rounded, size: 14),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
          if (_video != null) ...[
            const SizedBox(height: 8),
            _VideoTile(
              video: _video!,
              progress: _videoProgress,
              onRemove: _posting ? null : () => setState(() => _video = null),
            ),
          ],
          const SizedBox(height: 12),
          const Divider(color: AppColors.border),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: _posting || _video != null ? null : _addVideo,
              icon: const Icon(Icons.videocam_outlined),
              label: Text(l10n.republicAddVideo),
            ),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed:
                  _posting || _photos.length >= _maxPhotos ? null : _addPhotos,
              icon: const Icon(Icons.photo_library_outlined),
              label: Text(
                _photos.isEmpty
                    ? l10n.republicAddPhotos
                    : l10n.republicPhotoCount(_photos.length, _maxPhotos),
              ),
            ),
          ),
        ],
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
    final mb = video.bytes.length / (1024 * 1024);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.play_circle_outline_rounded, size: 32),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      video.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.body(weight: FontWeight.w600),
                    ),
                    Text(
                      progress == null
                          ? l10n.republicVideoSize(mb.toStringAsFixed(1))
                          : l10n.republicVideoUploading(
                              (progress! * 100).round(),
                            ),
                      style: AppTypography.body(
                        size: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              if (onRemove != null)
                IconButton(
                  tooltip: l10n.republicRemoveVideo,
                  onPressed: onRemove,
                  icon: const Icon(Icons.close_rounded),
                ),
            ],
          ),
          if (progress != null) ...[
            const SizedBox(height: 10),
            LinearProgressIndicator(
              value: progress,
              color: AppColors.accent,
              backgroundColor: AppColors.border,
            ),
          ],
        ],
      ),
    );
  }
}

/// "Posting" with a bar that fills as the post's files upload, full and
/// "Posted" once it is up, or that it failed (mobile#497). As wide as the
/// form, on any screen.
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
    return Semantics(
      liveRegion: true,
      label: label,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.brMd,
          border: Border.all(
            color: failed ? AppColors.error : AppColors.border,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  failed
                      ? Icons.error_outline_rounded
                      : posted
                          ? Icons.check_circle_rounded
                          : Icons.cloud_upload_outlined,
                  size: 18,
                  color: failed ? AppColors.error : AppColors.accent,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ExcludeSemantics(
                    child: Text(
                      label,
                      style: AppTypography.body(
                        size: 13,
                        weight: FontWeight.w600,
                        color: failed ? AppColors.error : AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (!failed) ...[
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: AppRadius.brPill,
                child: LinearProgressIndicator(
                  key: const Key('posting-progress'),
                  value: progress,
                  minHeight: 6,
                  color: AppColors.accent,
                  backgroundColor: AppColors.border,
                ),
              ),
            ],
          ],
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
              style: AppTypography.body(color: AppColors.textMuted),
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
