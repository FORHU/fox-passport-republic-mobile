import 'dart:ui' as ui;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/asset_url.dart';

/// Loads a pin's photo, small, for the drawings the native map shows; null
/// when it cannot be had.
typedef HomeMapPhotoLoader = Future<ui.Image?> Function(String url);

/// How wide a pin's photo is decoded: the selected pin is 60 points across,
/// up to 3 pixels a point.
const homeMapPhotoWidth = 180;

/// The photo file from the cache the rest of the app's photos use (fetched
/// once), decoded straight to a small image. Failures are logged, so a pin
/// without its photo says why in the console.
// ignore: specify_nonobvious_property_types
final homeMapPhotoLoaderProvider = Provider<HomeMapPhotoLoader>(
  (ref) => (url) async {
    try {
      final file = await CachedNetworkImageProvider.defaultCacheManager
          .getSingleFile(resolveAssetUrl(url));
      final bytes = await file.readAsBytes();
      // Only the width: the height follows the photo's shape.
      final codec = await ui.instantiateImageCodec(
        bytes,
        targetWidth: homeMapPhotoWidth,
      );
      try {
        return (await codec.getNextFrame()).image;
      } finally {
        codec.dispose();
      }
    } on Object catch (e) {
      debugPrint('Home map: no photo for a pin ($url): $e');
      return null;
    }
  },
);
