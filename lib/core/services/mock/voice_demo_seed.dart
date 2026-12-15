import 'dart:convert';
import 'dart:math';

import 'package:dio/dio.dart';

/// The demo account: sign in with this email (any password of 6+) against
/// the mock backend (`USE_MOCK=true`) to walk the Comment → private voice
/// flow.
const voiceDemoEmail = 'user@example.com';

/// The signed-in user's id in the mock backend (it signs everyone in as 1).
const voiceDemoMe = '1';

/// The Golden Hour Rooftop video post the demo comments sit on.
const voiceDemoPostId = 'golden-hour-video';

/// An error answer from the mock backend.
class MockHttpError implements Exception {
  const MockHttpError(this.status, this.message, [this.code]);

  final int status;
  final String message;
  final String? code;
}

/// Mock answers for voice comments, the Voice card, private voice requests,
/// their chats and the voice wallet, with the user@example.com demo data.
///
/// [seed] writes every row by a fixed id, so running it twice leaves the
/// same data. The API has none of these endpoints yet.
class VoiceDemoBackend {
  VoiceDemoBackend({
    required this.conversations,
    required this.messages,
    DateTime Function()? clock,
  }) : _now = clock ?? DateTime.now {
    seed();
  }

  /// The mock interceptor's own lists, which the demo chats join.
  final List<Map<String, dynamic>> conversations;
  final List<Map<String, dynamic>> messages;
  final DateTime Function() _now;

  /// The session token the demo sign-in gets, so a reload still knows it.
  static const demoToken = 'mock-voice-demo-token';

  static const requestPrice = 50;
  static const extendPrice = 30;
  static const _perDay = 10;

  final users = <String, Map<String, dynamic>>{};
  final comments = <String, Map<String, dynamic>>{};
  final requests = <String, Map<String, dynamic>>{};
  final chats = <String, Map<String, dynamic>>{};

  /// Tokens the demo user has, before holds.
  int wallet = 20;
  String acceptsFrom = 'everyone';

  /// Demo people the demo user follows.
  final following = <String>{};

  // ── Seed ────────────────────────────────────────────────────────────────

  static String _iso(DateTime t) => t.toUtc().toIso8601String();

  /// Bars for a note, the same every run for the same id.
  static List<double> waveform(String id, {int count = 36}) {
    final seed = id.codeUnits.fold(0, (a, b) => (a * 31 + b) & 0xffffff);
    final r = Random(seed);
    return [for (var i = 0; i < count; i++) (20 + r.nextInt(80)) / 100];
  }

  /// A voice note on the bundled placeholder file nearest [seconds].
  static Map<String, dynamic> note(
    String id,
    int seconds, {
    String? transcript,
  }) {
    const files = [5, 7, 8, 9, 12, 14];
    final file = files.reduce(
      (a, b) => (a - seconds).abs() <= (b - seconds).abs() ? a : b,
    );
    return {
      'id': id,
      'url': 'asset:assets/dev/voice/note_${'$file'.padLeft(2, '0')}.m4a',
      'durationMs': seconds * 1000,
      'waveform': waveform(id),
      'transcript': transcript,
    };
  }

  static Map<String, dynamic> _user(
    String id,
    String name, {
    List<String> roles = const ['Citizen'],
    bool foxer = false,
    bool verified = true,
    Map<String, dynamic>? intro,
    List<String> friends = const [],
    bool going = false,
    String accepts = 'everyone',
  }) =>
      {
        'id': id,
        'name': name,
        'imageUrl': null,
        'verified': verified,
        'roles': roles,
        'isFoxer': foxer,
        'intro': intro,
        'sharedEvent': going
            ? {
                'title': 'Golden Hour Rooftop',
                'when': 'Tonight 6 PM · Capitol Commons',
              }
            : null,
        'friendsInCommon': friends,
        'acceptsFrom': accepts,
      };

  void seed() {
    final now = _now();
    final ago = now.subtract;
    for (final u in [
      _user(voiceDemoMe, 'Paul Santos'),
      _user(
        'bianca',
        'Bianca',
        intro: note('intro-bianca', 8, transcript: 'Hi, I’m Bianca!'),
        friends: const ['Kai', 'Jules'],
        going: true,
      ),
      _user(
        'rina',
        'Rina',
        intro: note('intro-rina', 7),
        friends: const ['Kai', 'Mika'],
        going: true,
      ),
      _user('kai', 'Kai', verified: false, going: true),
      _user('jules', 'Jules', friends: const ['Kai'], going: true),
      _user('mika', 'Mika', accepts: 'following'),
      _user('marco', 'Marco', accepts: 'nobody'),
      _user(
        'pasig-after-dark',
        'Pasig After Dark',
        roles: const ['Event Foxer'],
        foxer: true,
      ),
    ]) {
      users[u['id'] as String] = u;
    }

    Map<String, dynamic> comment(
      String id,
      String authorId,
      Duration age, {
      String content = '',
      Map<String, dynamic>? voice,
      int likes = 0,
      bool likedByMe = false,
      bool pinned = false,
      bool likedByCreator = false,
      String? parentId,
    }) =>
        {
          'id': id,
          'author': {'id': authorId, 'name': users[authorId]!['name']},
          'content': content,
          'createdAt': _iso(ago(age)),
          'likesCount': likes,
          'isLikedByMe': likedByMe,
          'pinned': pinned,
          'likedByCreator': likedByCreator,
          'voice': voice,
          'parentId': parentId,
        };

    for (final c in [
      comment(
        'c-pinned',
        'pasig-after-dark',
        const Duration(hours: 2),
        content: 'Doors open 5:30. The first 20 through the door get a '
            'welcome drink, show your pass at the bar.',
        likes: 412,
        pinned: true,
      ),
      comment(
        'c-bianca',
        'bianca',
        const Duration(hours: 1),
        voice: note(
          'c-bianca',
          9,
          transcript: 'Saving this for Friday! Who wants to split a table?',
        ),
        likes: 128,
        likedByMe: true,
        likedByCreator: true,
      ),
      comment(
        'c-bianca-r1',
        'pasig-after-dark',
        const Duration(minutes: 45),
        content: '@Bianca tables of 4 are open, book through the event page!',
        likes: 36,
        parentId: 'c-bianca',
      ),
      comment(
        'c-bianca-r2',
        'jules',
        const Duration(minutes: 40),
        voice: note('c-bianca-r2', 5, transcript: 'I’m in, saving you a seat'),
        likes: 9,
        parentId: 'c-bianca',
      ),
      comment(
        'c-kai',
        'kai',
        const Duration(minutes: 35),
        content: 'Is there parking at Capitol Commons or should we Grab?',
        likes: 14,
      ),
      comment(
        'c-rina',
        'rina',
        const Duration(minutes: 30),
        voice: note(
          'c-rina',
          7,
          transcript: 'Went last month and the sunset from up there is '
              'unreal. Get there before six if you want the good seats by '
              'the rail.',
        ),
        likes: 22,
      ),
      comment(
        'c-mika',
        'mika',
        const Duration(minutes: 20),
        content: 'First time going, what’s the dress code?',
        likes: 3,
      ),
      comment(
        'c-marco',
        'marco',
        const Duration(minutes: 10),
        content: 'See you all up there 🌇',
        likes: 5,
      ),
    ]) {
      comments[c['id'] as String] = c;
    }

    requests['vr-rina'] = {
      'id': 'vr-rina',
      'fromId': 'rina',
      'toId': voiceDemoMe,
      'sentAt': _iso(ago(const Duration(hours: 3))),
      'heldTokens': requestPrice,
      'status': 'pending',
      'hello': note(
        'hello-rina',
        12,
        transcript: 'Hey! Heard your note about splitting a table Friday. '
            'I’m going too, want to grab one together?',
      ),
      'foundIn': 'Golden Hour Rooftop',
      'stamps': 14,
    };

    // Accepted an hour ago, so 23 h of voice are left.
    final accepted = ago(const Duration(hours: 1));
    requests['vr-bianca'] = {
      'id': 'vr-bianca',
      'fromId': voiceDemoMe,
      'toId': 'bianca',
      'sentAt': _iso(ago(const Duration(hours: 2))),
      'heldTokens': requestPrice,
      'status': 'accepted',
      'answeredAt': _iso(accepted),
      'opensUntil': _iso(accepted.add(const Duration(hours: 24))),
      'chargedTokens': requestPrice,
      'hello': note('hello-paul', 12),
      'foundIn': 'Golden Hour Rooftop',
    };
    chats['pv-bianca'] = {
      'otherId': 'bianca',
      'requestId': 'vr-bianca',
      'notes': <Map<String, dynamic>>[
        _chatNote(
          'pvn-1',
          voiceDemoMe,
          accepted,
          12,
          'Hey! Heard your note about splitting a table Friday…',
          heard: true,
        ),
        _chatNote(
          'pvn-2',
          'bianca',
          accepted.add(const Duration(minutes: 9)),
          9,
          'Haha yes! Table for 4, my friend Kim is coming too.',
          heard: true,
        ),
        _chatNote(
          'pvn-3',
          voiceDemoMe,
          accepted.add(const Duration(minutes: 11)),
          6,
          'Perfect, see you at the bar at 5:30.',
          heard: true,
        ),
        _chatNote(
          'pvn-4',
          'bianca',
          ago(const Duration(minutes: 1)),
          14,
          null,
        ),
      ],
    };
    _upsert(
      conversations,
      _privateConversation(
        'pv-bianca',
        users['bianca']!,
        at: ago(const Duration(minutes: 1)),
        unread: 1,
      ),
    );

    // A Citizen ↔ Foxer chat keeps text: the Capitol Rooftop venue inbox.
    _upsert(conversations, {
      'id': 'capitol-rooftop-inbox',
      'isGroup': false,
      'isInbox': true,
      'inbox': {
        'type': 'venue',
        'id': 'capitol-rooftop',
        'name': 'Capitol Rooftop',
      },
      'otherUser': null,
      'contextType': 'booking',
      'contextLabel': 'Golden Hour Rooftop · Sat 13 Dec · 5 PM · 4 guests',
      'lastMessageAt': _iso(ago(const Duration(minutes: 30))),
      'createdAt': _iso(ago(const Duration(days: 1))),
      'unreadCount': 0,
      'status': 'accepted',
      'isIncomingRequest': false,
      'lastMessage': {'content': 'This is the vibe 🔥', 'isMine': true},
      'isMuted': false,
      'isPinned': false,
      'pinnedAt': null,
    });
    for (final m in [
      _text(
        'cr-1',
        voiceDemoMe,
        ago(const Duration(hours: 2)),
        'Can we bring a cake?',
      ),
      _text(
        'cr-2',
        'capitol-rooftop',
        ago(const Duration(hours: 1, minutes: 50)),
        'Yes! We’ll keep it in the chiller. Your table is by the rail.',
        replyTo: 'Can we bring a cake?',
      ),
      _text(
        'cr-3',
        voiceDemoMe,
        ago(const Duration(minutes: 30)),
        'This is the vibe 🔥',
      ),
    ]) {
      _upsert(messages, m);
    }
  }

  Map<String, dynamic> _privateConversation(
    String id,
    Map<String, dynamic> other, {
    required DateTime at,
    int unread = 0,
  }) =>
      {
        'id': id,
        'isGroup': false,
        'isInbox': false,
        'otherUser': {
          'id': other['id'],
          'name': other['name'],
          'imgId': null,
          'roleType': <String>[],
          'identityVerifiedAt': '2026-01-01T00:00:00.000Z',
        },
        'contextType': null,
        'contextLabel': 'Private voice',
        'lastMessageAt': _iso(at),
        'createdAt': _iso(at),
        'unreadCount': unread,
        'status': 'accepted',
        'isIncomingRequest': false,
        'voiceOnly': true,
        'openedByVoiceRequest': true,
        'lastMessage': {'content': 'Voice message', 'isMine': false},
        'isMuted': false,
        'isPinned': false,
        'pinnedAt': null,
      };

  Map<String, dynamic> _chatNote(
    String id,
    String senderId,
    DateTime at,
    int seconds,
    String? transcript, {
    bool heard = false,
  }) =>
      {
        'id': id,
        'senderId': senderId,
        'createdAt': _iso(at),
        'heardAt': heard ? _iso(at.add(const Duration(minutes: 1))) : null,
        'voice': note(id, seconds, transcript: transcript),
      };

  Map<String, dynamic> _text(
    String id,
    String senderId,
    DateTime at,
    String content, {
    String? replyTo,
  }) =>
      {
        'id': id,
        'conversationId': 'capitol-rooftop-inbox',
        'senderId': senderId,
        'content': content,
        'readAt': _iso(at),
        'createdAt': _iso(at),
        'attachmentUrls': <String>[],
        if (replyTo != null) 'replyTo': {'content': replyTo},
      };

  static void _upsert(
    List<Map<String, dynamic>> list,
    Map<String, dynamic> row,
  ) {
    final i = list.indexWhere((r) => r['id'] == row['id']);
    if (i == -1) {
      list.add(row);
    } else {
      list[i] = row;
    }
  }

  // ── Profile and feed ────────────────────────────────────────────────────

  /// The demo user's /profile.
  static Map<String, dynamic> profile() => {
        'id': voiceDemoMe,
        'email': voiceDemoEmail,
        'name': 'Paul Santos',
        'username': 'paul.citizen',
        'country': 'Philippines',
        'state': '',
        'city': 'Pasig',
        'district': '',
        'roleType': <String>[],
        'identityVerifiedAt': '2026-11-02T00:00:00.000Z',
        'token': demoToken,
        'bio': 'Rooftops, sunsets, and good company.',
        'joinedAt': '2025-06-01T00:00:00.000Z',
      };

  /// The Golden Hour Rooftop video post, first in the feed.
  Map<String, dynamic> post() => {
        'id': voiceDemoPostId,
        'content': 'Golden Hour Rooftop, tonight 6 PM at Capitol Commons, '
            'Pasig. Sunset sets from 5:30. #GoldenHour #rooftop',
        'tab': 'community',
        'createdAt': _iso(_now().subtract(const Duration(hours: 3))),
        'likesCount': 1240,
        'commentsCount': 86 + _added(),
        'isLikedByMe': false,
        'mediaUrls': [
          'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4',
        ],
        'author': {'id': 'pasig-after-dark', 'name': 'Pasig After Dark'},
      };

  /// Comments the demo user added this run, all of them or one kind.
  int _added({bool? voice}) => comments.values
      .where(
        (c) =>
            (c['id'] as String).startsWith('c-new-') &&
            (voice == null || (c['voice'] != null) == voice),
      )
      .length;

  // ── Tokens ──────────────────────────────────────────────────────────────

  int get _held => requests.values
      .where((r) => r['fromId'] == voiceDemoMe && r['status'] == 'pending')
      .fold(0, (sum, r) => sum + (r['heldTokens'] as int));

  /// Tokens the demo user can spend: the wallet less what is on hold.
  int get tokens => wallet - _held;

  static MockHttpError _short(int need) => MockHttpError(
        402,
        'You need $need more Tokens.',
        'INSUFFICIENT_TOKENS',
      );

  /// Pending requests past 48 h expire, which releases their hold.
  void _settle() {
    final now = _now();
    for (final r in requests.values) {
      final sent = DateTime.parse(r['sentAt'] as String);
      if (r['status'] == 'pending' &&
          !now.isBefore(sent.add(const Duration(hours: 48)))) {
        r['status'] = 'expired';
      }
    }
  }

  Map<String, dynamic> _card(String id) {
    final u = users[id] ?? _user(id, 'Citizen', verified: false);
    return {
      ...u,
      'price': requestPrice,
      'following': following.contains(id),
      'canRequest': id != voiceDemoMe &&
          u['verified'] == true &&
          u['isFoxer'] != true &&
          u['acceptsFrom'] == 'everyone',
    };
  }

  Map<String, dynamic> _incoming(Map<String, dynamic> r) =>
      {...r, 'from': _card(r['fromId'] as String)};

  Map<String, dynamic> _sentVoice(String id, Map<String, String> fields) {
    final ms = int.tryParse(fields['durationMs'] ?? '') ?? 5000;
    // The demo plays a placeholder sound; the bars are the recorded ones.
    return {
      ...note(id, (ms / 1000).round()),
      'durationMs': ms,
      'waveform': _bars(fields['waveform']) ?? waveform(id),
    };
  }

  // ── Routing ─────────────────────────────────────────────────────────────

  /// The answer to one request, or null when it is not one of these
  /// endpoints. Throws [MockHttpError] for an error answer.
  Map<String, dynamic>? answer(
    String method,
    String fullPath,
    Object? data, [
    Map<String, dynamic> queryParameters = const {},
  ]) {
    _settle();
    // Callers may put the query in the path (`/voice-requests?box=in`).
    final uri = Uri.parse(fullPath);
    final path = uri.path;
    final query = {...queryParameters, ...uri.queryParameters};
    final body = data is Map ? data.cast<String, dynamic>() : null;
    final fields = data is FormData
        ? {for (final f in data.fields) f.key: f.value}
        : {for (final e in (body ?? {}).entries) e.key: '${e.value}'};
    Map<String, dynamic> ok(Object? d) => {'success': true, 'data': d};

    // Comments on the demo post.
    if (path == '/feed/$voiceDemoPostId/comments') {
      if (method == 'GET') {
        return {
          'success': true,
          'data': [
            for (final c in comments.values)
              if (c['parentId'] == null)
                {
                  ...c,
                  'replies': [
                    for (final r in comments.values)
                      if (r['parentId'] == c['id']) r,
                  ],
                },
          ],
          'counts': {
            'all': 86 + _added(),
            'voice': 31 + _added(voice: true),
            'text': 55 + _added(voice: false),
          },
        };
      }
      if (method == 'POST') {
        final id = 'c-new-${comments.length + 1}';
        comments[id] = {
          'id': id,
          'author': {'id': voiceDemoMe, 'name': 'Paul Santos'},
          'content': body?['content'] ?? '',
          'createdAt': _iso(_now()),
          'likesCount': 0,
          'parentId': body?['parentId'],
        };
        return ok(comments[id]);
      }
    }
    if (path == '/feed/$voiceDemoPostId/comments/voice' && method == 'POST') {
      final id = 'c-new-${comments.length + 1}';
      comments[id] = {
        'id': id,
        'author': {'id': voiceDemoMe, 'name': 'Paul Santos'},
        'content': '',
        'createdAt': _iso(_now()),
        'likesCount': 0,
        'parentId': fields['parentId'],
        'voice': _sentVoice(id, fields),
      };
      return ok(comments[id]);
    }

    // Follow, for the demo people only.
    final follow =
        RegExp(r'^/follows/([^/]+)(/status|/counts)?$').firstMatch(path);
    if (follow != null && users.containsKey(follow.group(1))) {
      final id = follow.group(1)!;
      switch ((method, follow.group(2))) {
        case ('GET', '/status'):
          return ok({
            'direction': following.contains(id) ? 'outgoing' : null,
            'status': following.contains(id) ? 'accepted' : null,
          });
        case ('GET', '/counts'):
          return ok({'followers': 40 + (following.contains(id) ? 1 : 0)});
        case ('DELETE', null):
          following.remove(id);
          return ok(null);
      }
    }
    if (path == '/follows' && method == 'POST') {
      final id = '${body?['targetId']}';
      if (users.containsKey(id)) {
        following.add(id);
        return ok({'status': 'accepted'});
      }
    }

    // Voice card and who may send requests.
    final card = RegExp(r'^/users/([^/]+)/voice-card$').firstMatch(path);
    if (card != null && method == 'GET') return ok(_card(card.group(1)!));
    if (path == '/users/me/voice-request-settings') {
      if (method == 'PUT' && body?['acceptsFrom'] is String) {
        acceptsFrom = body!['acceptsFrom'] as String;
      }
      return ok({'acceptsFrom': acceptsFrom});
    }

    // Requests.
    if (path == '/voice-requests' && method == 'GET') {
      if (query['box'] == 'out') {
        final since = _now().subtract(const Duration(days: 1));
        return ok([
          for (final r in requests.values)
            if (r['fromId'] == voiceDemoMe &&
                DateTime.parse(r['sentAt'] as String).isAfter(since))
              r,
        ]);
      }
      return ok([
        for (final r in requests.values)
          if (r['toId'] == voiceDemoMe) _incoming(r),
      ]);
    }
    if (path == '/voice-requests' && method == 'POST') {
      final toId = fields['toId'] ?? '';
      if (_card(toId)['canRequest'] != true) {
        throw const MockHttpError(403, 'They aren’t taking voice requests.');
      }
      final since = _now().subtract(const Duration(days: 1));
      final today = requests.values.where(
        (r) =>
            r['fromId'] == voiceDemoMe &&
            DateTime.parse(r['sentAt'] as String).isAfter(since),
      );
      if (today.length >= _perDay) {
        throw const MockHttpError(
          429,
          'Too many requests today.',
          'RATE_LIMITED',
        );
      }
      if (tokens < requestPrice) throw _short(requestPrice - tokens);
      final id = 'vr-${requests.length + 1}';
      requests[id] = {
        'id': id,
        'fromId': voiceDemoMe,
        'toId': toId,
        'sentAt': _iso(_now()),
        'heldTokens': requestPrice,
        'status': 'pending',
        'hello': _sentVoice('hello-$id', fields),
        'foundIn':
            fields['contextPostId'] == null ? null : 'Golden Hour Rooftop',
      };
      return ok(requests[id]);
    }
    final one = RegExp(r'^/voice-requests/([^/]+)(/accept|/decline)?$')
        .firstMatch(path);
    if (one != null) {
      final r = requests[one.group(1)];
      if (r == null) throw const MockHttpError(404, 'No such request.');
      if (one.group(2) == null) return ok(_incoming(r));
      if (r['status'] != 'pending') {
        throw MockHttpError(409, 'This request is already ${r['status']}.');
      }
      final now = _now();
      r['answeredAt'] = _iso(now);
      if (one.group(2) == '/decline') {
        r['status'] = 'declined';
        return ok(r);
      }
      // Accept: the sender's hold is charged and voice opens for 24 h.
      r
        ..['status'] = 'accepted'
        ..['opensUntil'] = _iso(now.add(const Duration(hours: 24)))
        ..['chargedTokens'] = r['heldTokens'];
      final fromId = r['fromId'] as String;
      final conversationId = 'pv-$fromId';
      chats[conversationId] = {
        'otherId': fromId,
        'requestId': r['id'],
        'notes': <Map<String, dynamic>>[
          {
            'id': 'pvn-${r['id']}',
            'senderId': fromId,
            'createdAt': r['sentAt'],
            'heardAt': _iso(now),
            'voice': r['hello'],
          },
        ],
      };
      _upsert(
        conversations,
        _privateConversation(conversationId, users[fromId]!, at: now),
      );
      return ok({'conversationId': conversationId});
    }

    // Private chats. Other conversations fall through to the mock's own.
    final chatPath = RegExp(
      '^/conversations/([^/]+)/'
      r'(private-voice|voice|voice-window/extend|notes/([^/]+)/heard)$',
    ).firstMatch(path);
    final chat = chatPath == null ? null : chats[chatPath.group(1)];
    if (chatPath != null && chat != null) {
      final request = requests[chat['requestId']]!;
      final notes = chat['notes'] as List<Map<String, dynamic>>;
      final until = DateTime.parse(request['opensUntil'] as String);
      switch (chatPath.group(2)) {
        case 'private-voice':
          return ok({
            'conversationId': chatPath.group(1),
            'other': _card(chat['otherId'] as String),
            'request': request,
            'notes': notes,
          });
        case 'voice':
          if (!_now().isBefore(until)) {
            throw const MockHttpError(403, 'This voice window has ended.');
          }
          final id = '${chatPath.group(1)}-${notes.length + 1}';
          notes.add({
            'id': id,
            'senderId': voiceDemoMe,
            'createdAt': _iso(_now()),
            'heardAt': null,
            'voice': _sentVoice(id, fields),
          });
          return ok({'id': id});
        case 'voice-window/extend':
          if (tokens < extendPrice) throw _short(extendPrice - tokens);
          wallet -= extendPrice;
          final from = until.isAfter(_now()) ? until : _now();
          request['opensUntil'] = _iso(from.add(const Duration(hours: 24)));
          return ok(request);
        default:
          for (final n in notes) {
            if (n['id'] == chatPath.group(3)) n['heardAt'] = _iso(_now());
          }
          return ok(null);
      }
    }

    // Voice wallet, on the existing voice shop endpoints.
    if (path == '/voice/shop') {
      return ok({
        'packages': <Object>[],
        'money': false,
        'tokenPacks': [
          {'id': 'tp-100', 'tokens': 100, 'pricePhp': 49},
          {'id': 'tp-300', 'tokens': 300, 'pricePhp': 129},
          {'id': 'tp-700', 'tokens': 700, 'pricePhp': 279},
        ],
      });
    }
    if (path == '/voice/balance') {
      return ok({
        'remaining': 0,
        'tokens': {'earned': tokens, 'bought': 0},
      });
    }
    if (path == '/voice/purchases') return ok(<Object>[]);
    final pack = RegExp(r'^/voice/token-packs/tp-(\d+)/pay$').firstMatch(path);
    if (pack != null && method == 'POST') {
      // Mock mode only: the stub gateway "pays" and the Tokens land at once.
      wallet += int.parse(pack.group(1)!);
      return ok({'clientSecret': 'mock_secret_tp_${pack.group(1)}'});
    }
    return null;
  }

  static List<double>? _bars(String? json) {
    if (json == null) return null;
    try {
      return [
        for (final v in jsonDecode(json) as List)
          if (v is num) v.toDouble(),
      ];
    } on FormatException {
      return null;
    }
  }
}
