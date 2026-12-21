import 'package:equatable/equatable.dart';
import 'package:flutter_template/features/republic/domain/post_extras.dart';
import 'package:flutter_template/features/republic/domain/reaction.dart';
import 'package:flutter_template/shared/catalog/catalog_item.dart';
import 'package:flutter_template/shared/voice/domain/voice_note.dart';
import 'package:flutter_template/shared/widgets/post_media.dart'
    show isVideoUrl;

String? _text(Object? v) =>
    v is String && v.trim().isNotEmpty ? v.trim() : null;

List<String> _categories(Object? v) => v is List
    ? [
        for (final c in v)
          if (_text(c) != null) _text(c)!,
      ]
    : const [];

/// Who wrote a post or a comment.
class PostAuthor extends Equatable {
  const PostAuthor({
    required this.id,
    required this.name,
    this.imageUrl,
    this.isDeleted = false,
  });

  factory PostAuthor.fromJson(Object? json) {
    final m =
        json is Map ? json.cast<String, dynamic>() : const <String, dynamic>{};
    return PostAuthor(
      id: '${m['id'] ?? ''}',
      name: _text(m['name']) ?? _text(m['username']) ?? '',
      imageUrl: _text(m['imgId']),
      isDeleted: m['isDeleted'] == true,
    );
  }

  final String id;
  final String name;
  final String? imageUrl;
  final bool isDeleted;

  @override
  List<Object?> get props => [id, name, imageUrl, isDeleted];
}

/// One post in the Republic feed.
/// Where a post was taken, never more precise than the city (api#646).
class PostLocation extends Equatable {
  const PostLocation({this.city, this.province, this.country});

  static PostLocation? tryParse(Object? json) {
    if (json is! Map) return null;
    String? text(Object? v) =>
        v is String && v.trim().isNotEmpty ? v.trim() : null;
    final place = PostLocation(
      city: text(json['city']),
      province: text(json['province']),
      country: text(json['country']),
    );
    return place.city == null ? null : place;
  }

  final String? city;
  final String? province;
  final String? country;

  @override
  List<Object?> get props => [city, province, country];
}

class Post extends Equatable {
  const Post({
    required this.id,
    required this.author,
    required this.content,
    required this.createdAt,
    this.tab = 'community',
    this.mediaUrls = const [],
    this.likesCount = 0,
    this.commentsCount = 0,
    this.sharesCount = 0,
    this.sendsCount = 0,
    this.repostsCount = 0,
    this.viewsCount = 0,
    this.myReaction,
    this.reactionCounts = const [],
    this.edited = false,
    this.isSavedByMe = false,
    this.type = 'citizen_experience',
    this.isPinned = false,
    this.resurfaced = false,
    this.isFeatured,
    this.poll,
    this.listing,
    this.packageId,
    this.packageCategories = const [],
    this.review,
    this.stamp,
    this.original,
    this.location,
  });

  factory Post.fromJson(Map<String, dynamic> json) => Post(
        id: '${json['id']}',
        author: PostAuthor.fromJson(json['author']),
        content: (json['content'] ?? '').toString().trim(),
        createdAt: DateTime.tryParse('${json['createdAt']}')?.toLocal(),
        tab: _text(json['tab']) ?? 'community',
        mediaUrls: [
          for (final u in json['mediaUrls'] as List? ?? const [])
            if (_text(u) != null) _text(u)!,
        ],
        likesCount: (json['likesCount'] as num?)?.toInt() ?? 0,
        commentsCount: (json['commentsCount'] as num?)?.toInt() ?? 0,
        sharesCount: (json['sharesCount'] as num?)?.toInt() ?? 0,
        sendsCount: (json['sendsCount'] as num?)?.toInt() ?? 0,
        repostsCount: (json['repostsCount'] as num?)?.toInt() ?? 0,
        viewsCount: (json['viewsCount'] as num?)?.toInt() ?? 0,
        // Older rows only say that it was liked.
        myReaction: ReactionType.tryParse(json['myReaction']) ??
            (json['isLikedByMe'] == true ? ReactionType.like : null),
        reactionCounts: ReactionCount.parseList(json['reactionCounts']),
        edited: json['editedAt'] != null,
        isSavedByMe: json['isSavedByMe'] == true,
        type: _text(json['type']) ?? 'citizen_experience',
        isPinned: json['isPinned'] == true,
        resurfaced: json['resurfaced'] == true,
        isFeatured:
            json['isFeatured'] is bool ? json['isFeatured'] as bool : null,
        poll: PostPoll.tryParse(json['poll']),
        listing: listingOf(_text(json['type']) ?? '', json),
        packageId: json['event'] is Map
            ? _text((json['event'] as Map)['templateId'])
            : null,
        packageCategories: json['event'] is Map
            ? _categories((json['event'] as Map)['categories'])
            : const [],
        review: PostReview.tryParse(json['review']),
        stamp: PostStamp.tryParse(json['stamp']),
        original: OriginalPost.tryParse(json['originalPost']),
        location: PostLocation.tryParse(json['location']),
      );

  final String id;
  final PostAuthor author;
  final String content;
  final DateTime? createdAt;
  final String tab;
  final List<String> mediaUrls;
  final int likesCount;
  final int commentsCount;

  /// Distinct people who shared it by link (app#303); sends and reposts are
  /// counted on their own.
  final int sharesCount;

  /// How many times it was sent in a message.
  final int sendsCount;

  /// How many reposts it has.
  final int repostsCount;

  /// Distinct signed-in people other than the author who saw it.
  final int viewsCount;
  final ReactionType? myReaction;
  bool get isLikedByMe => myReaction != null;

  /// How many of each reaction the post has, most chosen first. Empty when
  /// it has none, or when the server didn't say.
  final List<ReactionCount> reactionCounts;

  /// The reactions to show beside the total: the three most chosen, or the
  /// viewer's own when the counts are unknown.
  List<ReactionType> get topReactions {
    final chosen = reactionCounts.where((c) => c.count > 0);
    if (chosen.isEmpty) return [if (myReaction != null) myReaction!];
    return [for (final c in chosen.take(3)) c.type];
  }

  /// The first video the post carries, or null.
  String? get videoUrl => mediaUrls.where(isVideoUrl).firstOrNull;

  /// The poster the server keeps beside a video it has optimized: the same
  /// key with .jpg. Other videos have none.
  String? get posterUrl {
    final url = videoUrl;
    // Only the server's own optimized files have a poster beside them.
    final clean = url?.split('?').first;
    if (url == null || clean == null || !clean.toLowerCase().endsWith('.mp4')) {
      return null;
    }
    return '${clean.substring(0, clean.length - 4)}.jpg';
  }

  final bool edited;
  final bool isSavedByMe;

  /// `citizen_experience`, `poll`, `venue_spotlight`... see [PostTypes].
  final String type;
  final bool isPinned;

  /// For you only: an older post brought back into the mix ("From earlier").
  final bool resurfaced;

  /// For you only: whether this is the session's one featured post. Null in
  /// other lists, which fall back to [isPinned].
  final bool? isFeatured;

  /// Whether to show the "Featured in Republic" banner.
  bool get showsFeatured => isFeatured ?? isPinned;

  final PostPoll? poll;

  /// The venue, gear, service or event a marketplace post points at.
  final CatalogItem? listing;

  /// The public package an event post was made from (api#824), so I'm in
  /// opens the package and its dates. Null for anything else.
  final String? packageId;

  /// What the package behind an event post contains (api#868): `venues` when
  /// it has a venue, then each Provider category, such as `photography`.
  final List<String> packageCategories;
  final PostReview? review;
  final PostStamp? stamp;

  /// The post this one reposts.
  final OriginalPost? original;

  /// Where a video was taken (api#646); null for other posts.
  final PostLocation? location;

  Post copyWith({
    String? content,
    int? likesCount,
    int? commentsCount,
    int? sharesCount,
    int? sendsCount,
    int? repostsCount,
    int? viewsCount,
    ReactionType? myReaction,
    bool clearReaction = false,
    List<ReactionCount>? reactionCounts,
    bool? isSavedByMe,
    bool? edited,
    PostPoll? poll,
  }) =>
      Post(
        id: id,
        author: author,
        content: content ?? this.content,
        createdAt: createdAt,
        tab: tab,
        mediaUrls: mediaUrls,
        likesCount: likesCount ?? this.likesCount,
        commentsCount: commentsCount ?? this.commentsCount,
        sharesCount: sharesCount ?? this.sharesCount,
        sendsCount: sendsCount ?? this.sendsCount,
        repostsCount: repostsCount ?? this.repostsCount,
        viewsCount: viewsCount ?? this.viewsCount,
        myReaction: clearReaction ? null : myReaction ?? this.myReaction,
        reactionCounts: reactionCounts ?? this.reactionCounts,
        edited: edited ?? this.edited,
        isSavedByMe: isSavedByMe ?? this.isSavedByMe,
        type: type,
        isPinned: isPinned,
        resurfaced: resurfaced,
        isFeatured: isFeatured,
        poll: poll ?? this.poll,
        listing: listing,
        packageId: packageId,
        packageCategories: packageCategories,
        review: review,
        stamp: stamp,
        original: original,
        location: location,
      );

  @override
  List<Object?> get props => [
        id,
        author,
        content,
        createdAt,
        tab,
        mediaUrls,
        likesCount,
        commentsCount,
        sharesCount,
        sendsCount,
        repostsCount,
        viewsCount,
        myReaction,
        reactionCounts,
        edited,
        isSavedByMe,
        type,
        isPinned,
        resurfaced,
        isFeatured,
        poll,
        listing,
        packageId,
        packageCategories,
        review,
        stamp,
        original,
        location,
      ];
}

/// A comment, with the replies under it (one level).
class PostComment extends Equatable {
  const PostComment({
    required this.id,
    required this.author,
    required this.content,
    required this.createdAt,
    this.replies = const [],
    this.likesCount = 0,
    this.isLikedByMe = false,
    this.edited = false,
    this.voice,
    this.pinned = false,
    this.likedByCreator = false,
  });

  factory PostComment.fromJson(Map<String, dynamic> json) => PostComment(
        id: '${json['id']}',
        author: PostAuthor.fromJson(json['author']),
        content: (json['content'] ?? '').toString().trim(),
        createdAt: DateTime.tryParse('${json['createdAt']}')?.toLocal(),
        replies: [
          for (final r in json['replies'] as List? ?? const [])
            if (r is Map) PostComment.fromJson(r.cast<String, dynamic>()),
        ],
        likesCount: (json['likesCount'] as num?)?.toInt() ?? 0,
        isLikedByMe: json['isLikedByMe'] == true,
        edited:
            json['updatedAt'] != null && json['updatedAt'] != json['createdAt'],
        voice: voiceNoteFromJson(json['voice'], id: '${json['id']}'),
        pinned: json['pinned'] == true,
        likedByCreator: json['likedByCreator'] == true,
      );

  final String id;
  final PostAuthor author;
  final String content;
  final DateTime? createdAt;
  final List<PostComment> replies;
  final int likesCount;
  final bool isLikedByMe;
  final bool edited;

  /// A voice comment's note; null for a text comment.
  final VoiceNote? voice;

  /// Pinned by the post's creator, one at a time.
  final bool pinned;
  final bool likedByCreator;

  bool get isVoice => voice != null;

  @override
  List<Object?> get props => [
        id,
        author,
        content,
        createdAt,
        replies,
        likesCount,
        isLikedByMe,
        edited,
        voice,
        pinned,
        likedByCreator,
      ];
}

/// How many comments a post has in all, by kind. The server counts them all;
/// only the first page is loaded.
class CommentCounts extends Equatable {
  const CommentCounts({
    required this.all,
    required this.voice,
    required this.text,
  });

  /// Counted from the comments that were loaded, replies included.
  factory CommentCounts.of(List<PostComment> comments) {
    var all = 0;
    var voice = 0;
    for (final c in [
      for (final c in comments) ...[c, ...c.replies],
    ]) {
      all++;
      if (c.isVoice) voice++;
    }
    return CommentCounts(all: all, voice: voice, text: all - voice);
  }

  static CommentCounts? tryParse(Object? json) {
    if (json is! Map) return null;
    int n(Object? v) => (v as num?)?.toInt() ?? 0;
    return CommentCounts(
      all: n(json['all']),
      voice: n(json['voice']),
      text: n(json['text']),
    );
  }

  final int all;
  final int voice;
  final int text;

  @override
  List<Object?> get props => [all, voice, text];
}

/// A post's comments, pinned first, with the counts for the filter chips.
class CommentThread extends Equatable {
  CommentThread(List<PostComment> comments, {CommentCounts? counts})
      : comments = [
          ...comments.where((c) => c.pinned),
          ...comments.where((c) => !c.pinned),
        ],
        counts = counts ?? CommentCounts.of(comments);

  final List<PostComment> comments;
  final CommentCounts counts;

  @override
  List<Object?> get props => [comments, counts];
}

/// One page of the feed and where the next one starts (null at the end).
class FeedPage extends Equatable {
  const FeedPage({required this.posts, this.nextCursor, this.anchor});

  final List<Post> posts;
  final String? nextCursor;

  /// For you only: when the session started, in server time. Posts after it
  /// are not in the session; they come through the "New posts" pill.
  final DateTime? anchor;

  @override
  List<Object?> get props => [posts, nextCursor, anchor];
}

/// How the main feed is ordered (app#308).
enum FeedMode {
  /// Fresh posts first, a new mix each visit, with older posts brought back.
  forYou('foryou'),

  /// Strictly newest first.
  recent('recent');

  const FeedMode(this.apiName);

  /// The API's `mode` value.
  final String apiName;
}
