import 'package:equatable/equatable.dart';

/// A citizen's personal code and the link their QR holds (api#605).
///
/// The code is random, never the account id. Scanned with an ordinary camera
/// the link opens their public page; scanned by the door team in the app it
/// is their check-in.
class PersonalCode extends Equatable {
  const PersonalCode({required this.code, required this.url});

  factory PersonalCode.fromJson(Object? json) {
    final data = json is Map ? json['data'] : null;
    final code = data is Map ? data['code'] : null;
    final url = data is Map ? data['url'] : null;
    if (code is! String || code.isEmpty || url is! String || url.isEmpty) {
      throw const FormatException('Personal code response is incomplete');
    }
    return PersonalCode(code: code, url: url);
  }

  final String code;

  /// What the QR holds: `<site>/u/<code>`.
  final String url;

  @override
  List<Object?> get props => [code, url];
}
