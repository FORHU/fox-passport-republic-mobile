import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/republic/data/media_picker.dart';
import 'package:flutter_template/features/republic/domain/new_post.dart';
import 'package:flutter_template/features/republic/domain/post.dart';
import 'package:flutter_template/features/republic/domain/post_extras.dart';
import 'package:flutter_template/features/republic/domain/provider_card.dart';
import 'package:flutter_template/features/republic/domain/reaction.dart';
import 'package:flutter_template/shared/voice/data/voice_recorder.dart';

/// Reads and writes the Republic feed: posts, likes and comments.
class RepublicRepository {
  RepublicRepository(this._api);

  final ApiService _api;

  static const pageSize = 10;

  /// Not a tab of the feed: the posts this person saved. Passed as [feed]'s
  /// tab so one controller serves both.
  static const savedTab = 'saved';

  /// Not a tab either: reels from the viewer's place outwards (api#646).
  /// The controller finds the place; the repository only asks.
  static const reelsTab = 'reels';

  /// A feed of one person's posts is a tab named `author:<id>`.
  static const authorPrefix = 'author:';
  static String authorTab(String authorId) => '$authorPrefix$authorId';

  /// Not a tab either: one post, read by its id. Passed as [feed]'s tab so a
  /// single post gets the same actions as a post in the list.
  static const _postPrefix = 'post:';
  static String postTab(String postId) => '$_postPrefix$postId';

  /// Home's grid, narrowed: a tab named `home:` plus the categories and
  /// words, as a query string (api#871). Null when nothing narrows it, so
  /// Home shares the plain feed.
  static const homePrefix = 'home:';
  static String? homeTab({
    List<String> categories = const [],
    String search = '',
  }) {
    final words = search.trim();
    if (categories.isEmpty && words.isEmpty) return null;
    final query = Uri(
      queryParameters: {
        if (categories.isNotEmpty) 'categories': categories.join(','),
        if (words.isNotEmpty) 'search': words,
      },
    ).query;
    return '$homePrefix$query';
  }

  /// One page of posts. [tab] is `community`, `marketplace` or `partners`;
  /// null is all of them.
  ///
  /// [search] keeps posts that mention the words (a `#tag` works too).
  ///
  /// [mode] orders the main feed (For you or Recent). Left out, the server
  /// keeps its original order, which the saved list and profiles still use.
  Future<FeedPage> feed({
    String? tab,
    String? cursor,
    String? search,
    FeedMode? mode,
    int limit = pageSize,
  }) async {
    if (tab != null && tab.startsWith(_postPrefix)) {
      final one = await post(tab.substring(_postPrefix.length));
      return FeedPage(posts: [if (one != null) one]);
    }
    final author = tab != null && tab.startsWith(authorPrefix)
        ? tab.substring(authorPrefix.length)
        : null;
    final home = tab != null && tab.startsWith(homePrefix)
        ? Uri.splitQueryString(tab.substring(homePrefix.length))
        : null;
    final words = home != null ? home['search'] : search;
    final body = await _api.get(
      tab == savedTab ? ApiEndpoints.feedSaved : ApiEndpoints.feed,
      query: {
        'limit': limit,
        if (author != null) 'authorId': author,
        if (home?['categories'] != null) 'categories': home!['categories'],
        if (tab != null && tab != savedTab && author == null && home == null)
          'tab': tab,
        if (cursor != null) 'cursor': cursor,
        if (words != null && words.isNotEmpty) 'search': words,
        if (mode != null && tab != savedTab) 'mode': mode.apiName,
      },
    );
    if (body is! Map) return const FeedPage(posts: []);
    final data = body['data'];
    final next = body['nextCursor'];
    final anchor = body['anchor'];
    return FeedPage(
      posts: [
        for (final p in data as List? ?? const [])
          if (p is Map) Post.fromJson(p.cast<String, dynamic>()),
      ],
      nextCursor: next is String && next.isNotEmpty ? next : null,
      anchor: anchor is String ? DateTime.tryParse(anchor) : null,
    );
  }

  /// The categories a Home tab ([homeTab]) narrows to: empty for every
  /// category, null when it is not a Home tab without words, so Foxers
  /// without reels are only shown when nothing is searched.
  static List<String>? homeTabCategories(String? tab) {
    if (tab == null) return const [];
    if (!tab.startsWith(homePrefix)) return null;
    final query = Uri.splitQueryString(tab.substring(homePrefix.length));
    if ((query['search'] ?? '').isNotEmpty) return null;
    final list = query['categories'];
    return list == null || list.isEmpty ? const [] : list.split(',');
  }

  /// One page of Foxers with a listing in [categories] (every category when
  /// empty) and no reel yet (api#871).
  Future<ProviderCardPage> providerCards({
    List<String> categories = const [],
    String? cursor,
    int limit = pageSize,
  }) async {
    final body = await _api.get(
      ApiEndpoints.feedProviders,
      query: {
        'limit': limit,
        if (categories.isNotEmpty) 'categories': categories.join(','),
        if (cursor != null) 'cursor': cursor,
      },
    );
    if (body is! Map) return const ProviderCardPage(cards: []);
    final next = body['nextCursor'];
    return ProviderCardPage(
      cards: [
        for (final c in body['data'] as List? ?? const [])
          if (c is Map) ProviderCard.fromJson(c.cast<String, dynamic>()),
      ].whereType<ProviderCard>().toList(),
      nextCursor: next is String && next.isNotEmpty ? next : null,
    );
  }

  /// One page of videos, nearest to the viewer first (api#646). [country] is
  /// the ISO code; [city] and [province] sharpen the order when known.
  Future<FeedPage> reels({
    required String country,
    String? city,
    String? province,
    String? cursor,
    int limit = pageSize,
  }) async {
    final body = await _api.get(
      ApiEndpoints.feedReels,
      query: {
        'country': country,
        if (city != null) 'city': city,
        if (province != null) 'province': province,
        if (cursor != null) 'cursor': cursor,
        'limit': limit,
      },
    );
    if (body is! Map) return const FeedPage(posts: []);
    final next = body['nextCursor'];
    return FeedPage(
      posts: [
        for (final p in body['data'] as List? ?? const [])
          if (p is Map) Post.fromJson(p.cast<String, dynamic>()),
      ],
      nextCursor: next is String && next.isNotEmpty ? next : null,
    );
  }

  /// How many posts the viewer may see were created after [since] on [tab]
  /// (null is all), not counting their own. Drives the "New posts" pill.
  Future<int> newPostsCount({required DateTime since, String? tab}) async {
    final body = await _api.get(
      ApiEndpoints.feedNewCount,
      query: {
        'since': since.toUtc().toIso8601String(),
        if (tab != null) 'tab': tab,
      },
    );
    final data = body is Map ? body['data'] : null;
    final count = data is Map ? data['count'] : null;
    return count is num ? count.toInt() : 0;
  }

  /// Reacts to a post, or takes the reaction back (`type: null`).
  Future<void> setReaction(String postId, ReactionType? type) async {
    await _api.post(ApiEndpoints.feedReaction(postId), {'type': type?.name});
  }

  /// How many people chose each reaction on a post.
  Future<List<ReactionCount>> reactions(String postId) async {
    final body = await _api.get(ApiEndpoints.feedReactions(postId));
    return ReactionCount.parseList(body is Map ? body['data'] : null);
  }

  /// The first page of comments, with the server's counts when it sends
  /// them (`counts: {all, voice, text}`).
  Future<CommentThread> comments(String postId) async {
    final body = await _api.get(ApiEndpoints.feedComments(postId));
    final data = body is Map ? body['data'] : null;
    return CommentThread(
      [
        for (final c in data as List? ?? const [])
          if (c is Map) PostComment.fromJson(c.cast<String, dynamic>()),
      ],
      counts: CommentCounts.tryParse(body is Map ? body['counts'] : null),
    );
  }

  /// Posts a voice comment (up to 60 s) with its bars and length.
  Future<void> addVoiceComment(
    String postId,
    VoiceRecording recording, {
    String? parentId,
  }) async {
    await _api.upload(
      ApiEndpoints.feedVoiceComments(postId),
      FormData.fromMap({
        'file': MultipartFile.fromBytes(
          recording.clip.bytes,
          filename: recording.clip.name,
        ),
        'durationMs': recording.duration.inMilliseconds,
        'waveform': jsonEncode(recording.waveform),
        if (parentId != null) 'parentId': parentId,
      }),
      timeout: const Duration(minutes: 1),
    );
  }

  Future<void> addComment(
    String postId,
    String content, {
    String? parentId,
  }) async {
    await _api.post(ApiEndpoints.feedComments(postId), {
      'content': content.trim(),
      if (parentId != null) 'parentId': parentId,
    });
  }

  /// Likes a comment, or takes the like back. Returns what the server now
  /// has: whether it is liked and how many likes it has.
  Future<({bool liked, int count})> toggleCommentLike(
    String postId,
    String commentId,
  ) async {
    final body = await _api.post(
      ApiEndpoints.feedCommentLike(postId, commentId),
    );
    final data = body is Map ? body['data'] : null;
    return (
      liked: data is Map && data['liked'] == true,
      count: data is Map ? (data['likesCount'] as num?)?.toInt() ?? 0 : 0,
    );
  }

  Future<void> editComment(
    String postId,
    String commentId,
    String content,
  ) async {
    await _api.patch(
      ApiEndpoints.feedComment(postId, commentId),
      {'content': content.trim()},
    );
  }

  Future<void> deleteComment(String postId, String commentId) async {
    await _api.delete(ApiEndpoints.feedComment(postId, commentId));
  }

  /// One post as the server has it now.
  Future<Post?> post(String postId) async {
    final body = await _api.get(ApiEndpoints.feedPost(postId));
    final data = body is Map ? body['data'] : null;
    return data is Map ? Post.fromJson(data.cast<String, dynamic>()) : null;
  }

  /// Sends a post and returns its id (null if the answer has none). The API
  /// puts it on the right tab for its type.
  Future<String?> createPost(NewPost post) async {
    final body = await _api.post(ApiEndpoints.feed, post.toJson());
    final data = body is Map ? body['data'] : null;
    final id = data is Map ? data['id'] : null;
    return id == null ? null : '$id';
  }

  /// Uploads a photo or a video and returns its public URL, to attach to a
  /// post. A video gets time to send, and [onProgress] hears how far it is.
  Future<String> uploadMedia(
    PickedMedia photo, {
    void Function(int sent, int total)? onProgress,
  }) async {
    final form = FormData.fromMap({
      'file': MultipartFile.fromBytes(photo.bytes, filename: photo.name),
    });
    // A video always gets the long upload; a photo too when someone is
    // following its progress (the Posting bar, mobile#497).
    final body = photo.isVideo || onProgress != null
        ? await _api.upload(
            ApiEndpoints.uploadFile,
            form,
            onProgress: onProgress,
          )
        : await _api.post(ApiEndpoints.uploadFile, form);
    final file = body is Map ? body['file'] : null;
    final url = (file is Map ? file['url'] : null) ??
        (body is Map ? body['url'] : null);
    if (url is! String) throw const FormatException('No url in the upload');
    return url;
  }

  /// People whose name or username starts with [query], for an @mention.
  Future<List<MentionCandidate>> mentionCandidates(String query) async {
    final body = await _api.get(
      ApiEndpoints.feedMentionSearch,
      query: {'q': query},
    );
    final data = body is Map ? body['data'] : null;
    return [
      for (final row in data as List? ?? const [])
        if (MentionCandidate.tryParse(row) case final c?) c,
    ];
  }

  /// The venues [userId] hosts, to spotlight in a post.
  Future<List<VenueChoice>> myVenues(String userId) async {
    final body = await _api.get(
      ApiEndpoints.venues,
      query: {'hostId': userId, 'limit': 100},
    );
    final rows = body is Map ? (body['venues'] ?? body['data']) as List? : null;
    return [
      for (final row in rows ?? const [])
        if (row is Map && row['id'] != null && row['name'] is String)
          VenueChoice(id: '${row['id']}', name: row['name'] as String),
    ];
  }

  /// Publishes a post of your own that quotes [postId]; the caption may be
  /// empty. Returns the new post's id, so it can be undone, or null when the
  /// server didn't say.
  Future<String?> repost(String postId, String caption) async {
    final body = await _api
        .post(ApiEndpoints.feedRepost(postId), {'caption': caption.trim()});
    final data = body is Map ? body['data'] : null;
    final id = data is Map ? data['id'] : null;
    return id is String ? id : null;
  }

  /// Counts a share by link. The server counts each person once per post, so
  /// a repeat changes nothing. Returns the post's share count, or null when
  /// the server didn't say.
  Future<int?> trackShare(String postId) async {
    final body = await _api.post(ApiEndpoints.feedShare(postId));
    final data = body is Map ? body['data'] : null;
    final count = data is Map ? data['sharesCount'] : null;
    return count is num ? count.toInt() : null;
  }

  /// Records that the signed-in person saw these posts. Returns the ids the
  /// server counted: a first view, by someone other than the author.
  Future<List<String>> recordViews(List<String> postIds) async {
    final body = await _api.post(ApiEndpoints.feedViews, {'postIds': postIds});
    final data = body is Map ? body['data'] : null;
    final recorded = data is Map ? data['recorded'] : null;
    return [
      if (recorded is List)
        for (final id in recorded)
          if (id is String) id,
    ];
  }

  /// Saves a post, or takes it back out. Returns whether it is now saved.
  Future<bool> toggleSave(String postId) async {
    final body = await _api.post(ApiEndpoints.feedSave(postId));
    final data = body is Map ? body['data'] : null;
    return data is Map && data['saved'] == true;
  }

  /// Votes for an option, or takes the vote back by choosing it again.
  /// Returns the poll as the server now has it.
  Future<PostPoll?> vote(String postId, String optionId) async {
    final body = await _api.post(
      ApiEndpoints.feedPollVote(postId),
      {'optionId': optionId},
    );
    return PostPoll.tryParse(body is Map ? body['data'] : null);
  }

  /// Stops showing a post that is someone else's, for this person only.
  Future<void> hide(String postId) async {
    await _api.post(ApiEndpoints.feedHide(postId));
  }

  Future<void> delete(String postId) async {
    await _api.delete(ApiEndpoints.feedPost(postId));
  }

  Future<void> edit(String postId, String content) async {
    await _api
        .patch(ApiEndpoints.feedPost(postId), {'content': content.trim()});
  }

  Future<void> report(String postId, String reason) async {
    await _api.post(ApiEndpoints.reports, {
      'targetType': 'post',
      'targetId': postId,
      'reason': reason,
    });
  }
}

final republicRepositoryProvider = Provider<RepublicRepository>(
  (ref) => RepublicRepository(ref.watch(apiServiceProvider)),
);

// The family type is long and adds nothing here, so it is left inferred.
// ignore: specify_nonobvious_property_types
final postCommentsProvider =
    FutureProvider.autoDispose.family<CommentThread, String>(
  (ref, postId) => ref.watch(republicRepositoryProvider).comments(postId),
);
