import 'package:flutter/material.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';

/// The FoxPassport mark: the white fox head with the keyhole, same file the web
/// app's `BrandLogo` uses (`foxonlylogo.png`). The file is white on
/// transparent; it paints in `fox.ink` unless given a [color].
class FoxLogo extends StatelessWidget {
  const FoxLogo({this.size = 28, this.color, super.key});

  static const assetPath = 'assets/images/foxonlylogo.png';

  final double size;

  /// Paints the whole mark in one colour; null uses `fox.ink`.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      assetPath,
      width: size,
      height: size,
      fit: BoxFit.contain,
      color: color ?? context.fox.ink,
      colorBlendMode: BlendMode.srcIn,
      semanticLabel: 'FoxPassport logo',
    );
  }
}
