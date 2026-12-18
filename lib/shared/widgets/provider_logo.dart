import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// The sign-in providers whose official marks the app draws.
enum ProviderLogoKind { google, facebook }

/// A provider's official mark, in its own colours, for "Continue with …"
/// buttons. Google's and Meta's branding rules ask sign-in buttons to show
/// their real logo, not a substitute icon.
class ProviderLogo extends StatelessWidget {
  const ProviderLogo(this.kind, {this.size = 20, super.key});

  final ProviderLogoKind kind;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.string(
      switch (kind) {
        ProviderLogoKind.google => _google,
        ProviderLogoKind.facebook => _facebook,
      },
      width: size,
      height: size,
      excludeFromSemantics: true,
    );
  }
}

const _google = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48">
<path fill="#EA4335" d="M24 9.5c3.5 0 6.6 1.2 9 3.5l6.7-6.7C35.6 2.4 30.2 0 24 0 14.6 0 6.6 5.4 2.6 13.2l7.8 6.1C12.3 13.6 17.7 9.5 24 9.5z"/>
<path fill="#4285F4" d="M46.1 24.5c0-1.6-.1-3.1-.4-4.5H24v9h12.4c-.5 2.9-2.2 5.3-4.6 6.9l7.5 5.8c4.4-4 6.8-10 6.8-17.2z"/>
<path fill="#FBBC05" d="M10.4 28.7c-.5-1.4-.8-3-.8-4.7s.3-3.3.8-4.7l-7.8-6.1C.9 16.5 0 20.1 0 24s.9 7.5 2.6 10.8l7.8-6.1z"/>
<path fill="#34A853" d="M24 48c6.5 0 11.9-2.1 15.9-5.8l-7.5-5.8c-2.1 1.4-4.8 2.3-8.4 2.3-6.3 0-11.7-4.1-13.6-9.8l-7.8 6.1C6.6 42.6 14.6 48 24 48z"/>
</svg>
''';

const _facebook = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">
<circle cx="12" cy="12" r="12" fill="#1877F2"/>
<path fill="#FFFFFF" d="M13.4 19.5v-6h2l.3-2.4h-2.3V9.6c0-.7.2-1.2 1.2-1.2h1.2V6.3c-.2 0-1-.1-1.8-.1-1.8 0-3 1.1-3 3.1v1.8H9v2.4h2v6h2.4z"/>
</svg>
''';
