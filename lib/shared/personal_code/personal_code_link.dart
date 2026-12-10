/// The code in a scanned personal QR, or null when it isn't one (api#605).
///
/// Takes the last path segment of an `http(s)` link that has a `/u/` before
/// it, so a ticket QR, a perk QR or any other link is not mistaken for one.
/// Lives here, not in a feature, because both My QR (which shows the link)
/// and the door (which reads it) need it.
String? personalCodeFromScan(String scanned) {
  final uri = Uri.tryParse(scanned.trim());
  if (uri == null || !(uri.scheme == 'https' || uri.scheme == 'http')) {
    return null;
  }
  final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
  if (segments.length < 2 || segments[segments.length - 2] != 'u') {
    return null;
  }
  final code = segments.last;
  return RegExp(r'^[a-f0-9]{32}$').hasMatch(code) ? code : null;
}
