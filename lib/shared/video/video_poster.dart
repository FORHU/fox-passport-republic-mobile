/// The poster the server keeps beside a video it has optimized: the same key
/// with `.jpg`. Other videos have none, so this is null for them.
String? videoPosterUrl(String? url) {
  final clean = url?.split('?').first;
  if (clean == null || !clean.toLowerCase().endsWith('.mp4')) return null;
  return '${clean.substring(0, clean.length - 4)}.jpg';
}
