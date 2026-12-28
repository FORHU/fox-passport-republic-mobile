import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/shared/voice/domain/voice_note.dart';

/// Saves a file at [url] to [path].
typedef VoiceNoteDownload = Future<void> Function(String url, String path);

/// Voice notes kept on the phone after their first play, so a replay, or the
/// same note heard again in another chat, is not downloaded a second time.
///
/// A note is saved under the last part of its address's path (its stored
/// file's name, such as `<uuid>.m4a`), not the whole address: a signed
/// address changes each time the API sends it, the file it points at does
/// not. Each account has a folder of its own, and the others' are removed
/// when it opens, so signing out or in as someone else leaves no one's notes
/// behind. The folder stays under [maxBytes]: the notes played longest ago
/// go first. A note taken down in its chat stays until then, and is never
/// shown, since the chat no longer lists it.
class VoiceNoteCache {
  VoiceNoteCache({
    required Directory root,
    required String? userId,
    VoiceNoteDownload? download,
    this.maxBytes = defaultMaxBytes,
  })  : _root = root,
        _userId = userId,
        _download = download ?? _dioDownload;

  /// About 280 notes of 30 seconds at the API's 48 kbps.
  static const int defaultMaxBytes = 50 * 1024 * 1024;

  final Directory _root;
  final String? _userId;
  final VoiceNoteDownload _download;
  final int maxBytes;

  /// Saves already under way, so two pills of one note download it once.
  final _saving = <String, Future<File?>>{};

  static final _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
    ),
  );

  static Future<void> _dioDownload(String url, String path) async {
    await _dio.download(url, path);
  }

  /// This account's folder, or null when nobody is signed in or the id is
  /// not safe to use as a folder name.
  Directory? get _folder {
    final id = _userId;
    if (id == null || !RegExp(r'^[A-Za-z0-9_-]{1,64}$').hasMatch(id)) {
      return null;
    }
    return Directory('${_root.path}/$id');
  }

  /// The file name a note is kept under, or null when its address names none
  /// that is safe to use as one.
  @visibleForTesting
  static String? keyFor(String url) {
    final segments = Uri.tryParse(url)?.pathSegments ?? const <String>[];
    if (segments.isEmpty) return null;
    final name = segments.last;
    if (name.isEmpty || name.length > 120) return null;
    if (!RegExp(r'^[A-Za-z0-9._-]+$').hasMatch(name)) return null;
    if (name.startsWith('.')) return null;
    return name;
  }

  /// Removes every account's folder but this one's, and all of them when
  /// nobody is signed in.
  Future<void> dropOtherAccounts() async {
    if (!_root.existsSync()) return;
    for (final entry in _root.listSync()) {
      if (entry is Directory && entry.path != _folder?.path) {
        try {
          await entry.delete(recursive: true);
        } on FileSystemException {
          // Tried again the next time a cache opens.
        }
      }
    }
  }

  /// The note's file on the phone: the saved one, or one saved now from
  /// [url], the address to fetch it from. Null when it can't be kept, and
  /// the caller plays it from the network as before.
  Future<File?> fileFor(VoiceNote note, String url) {
    final folder = _folder;
    final key = keyFor(note.url);
    if (folder == null || key == null) return Future.value();
    final file = File('${folder.path}/$key');
    if (file.existsSync()) {
      // Played now: the last to go when the folder is trimmed.
      unawaited(_touch(file));
      return Future.value(file);
    }
    final pending = _saving[key];
    if (pending != null) return pending;
    final saving = _save(key, folder, file, url);
    _saving[key] = saving;
    return saving;
  }

  Future<File?> _save(
    String key,
    Directory folder,
    File file,
    String url,
  ) async {
    final part = File('${file.path}.part');
    try {
      await folder.create(recursive: true);
      await _download(url, part.path);
      if (!part.existsSync() || part.lengthSync() == 0) return null;
      await part.rename(file.path);
      await trim();
      return file.existsSync() ? file : null;
    } on Object {
      if (part.existsSync()) {
        try {
          await part.delete();
        } on FileSystemException {
          // Left for the next trim.
        }
      }
      return null;
    } finally {
      // Gone from the map once settled, so a later play starts afresh.
      _saving.remove(key)?.ignore();
    }
  }

  Future<void> _touch(File file) async {
    try {
      await file.setLastModified(DateTime.now());
    } on FileSystemException {
      // Only the order of trimming depends on it.
    }
  }

  /// Removes the notes played longest ago until the folder fits [maxBytes].
  Future<void> trim() async {
    final folder = _folder;
    if (folder == null || !folder.existsSync()) return;
    final files = folder.listSync().whereType<File>().toList()
      ..sort((a, b) => a.lastModifiedSync().compareTo(b.lastModifiedSync()));
    var total = files.fold<int>(0, (sum, f) => sum + f.lengthSync());
    for (final file in files) {
      if (total <= maxBytes) break;
      total -= file.lengthSync();
      try {
        await file.delete();
      } on FileSystemException {
        // Counted as gone; tried again on the next trim.
      }
    }
  }

  /// Empties this account's folder.
  Future<void> clear() async {
    final folder = _folder;
    if (folder == null || !folder.existsSync()) return;
    await folder.delete(recursive: true);
  }
}

/// The signed-in account's voice note cache, or null in a browser, which
/// keeps no files. Opening it for an account removes every other account's
/// notes.
final voiceNoteCacheProvider = Provider<VoiceNoteCache?>((ref) {
  if (kIsWeb) return null;
  final cache = VoiceNoteCache(
    root: Directory('${Directory.systemTemp.path}/voice-notes'),
    userId: ref.watch(currentUserIdProvider),
  );
  unawaited(cache.dropOtherAccounts());
  return cache;
});
