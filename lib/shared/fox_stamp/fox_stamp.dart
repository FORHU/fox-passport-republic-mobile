import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/shared/fox_stamp/fox_stamp_svg.dart';
import 'package:flutter_template/theme/tokens/colors.dart';
import 'package:intl/intl.dart';

/// "02 DEC 2026", the date line a stamp carries.
String formatStampDate(DateTime date) =>
    DateFormat('dd MMM yyyy', 'en_US').format(date.toLocal()).toUpperCase();

/// The one FoxPassport passport stamp (mobile#572): the oval, "FOX PASSPORT",
/// two stars and the fox, with the place name and a second line (the date,
/// or the city where the date is private) in the band. Every stamp is drawn
/// from its own data; no stamp image is stored.
class FoxStamp extends StatelessWidget {
  const FoxStamp({
    super.key,
    this.placeName,
    this.detail,
    this.width = 160,
  });

  /// The Venue or Place, in the band's first line.
  final String? placeName;

  /// The band's second line: the date, or the city.
  final String? detail;

  final double width;

  // The design's viewBox is 420 x 320, from (-35, -35); its band is the
  // rectangle (22, 104) 306 x 52, and the whole stamp is tilted -4 degrees.
  static const double _vbW = 420;
  static const double _vbH = 320;

  @override
  Widget build(BuildContext context) {
    final height = width * _vbH / _vbW;
    final name = (placeName ?? '').trim().toUpperCase();
    final second = (detail ?? '').trim().toUpperCase();
    final label = context.l10n.foxStampLabel(
      [
        if (placeName != null && placeName!.trim().isNotEmpty)
          placeName!.trim(),
        if (detail != null && detail!.trim().isNotEmpty) detail!.trim(),
      ].join(', '),
    );
    final unit = width / _vbW;

    return Semantics(
      label: label,
      image: true,
      excludeSemantics: true,
      child: SizedBox(
        width: width,
        height: height,
        child: Stack(
          children: [
            Positioned.fill(child: SvgPicture.string(foxStampSvg)),
            Positioned(
              left: (22 + 35) * unit,
              top: (104 + 35) * unit,
              width: 306 * unit,
              height: 52 * unit,
              child: Transform.rotate(
                angle: -4 * math.pi / 180,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10 * unit,
                    vertical: 4 * unit,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        flex: 3,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            name.isEmpty ? 'FOXPASSPORT' : name,
                            maxLines: 1,
                            style: TextStyle(
                              color: AppColors.stampInk,
                              fontWeight: FontWeight.w900,
                              fontSize: 24 * unit,
                              letterSpacing: 1 * unit,
                              height: 1,
                            ),
                          ),
                        ),
                      ),
                      if (second.isNotEmpty)
                        Flexible(
                          flex: 2,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              second,
                              maxLines: 1,
                              style: TextStyle(
                                color: AppColors.stampInk,
                                fontWeight: FontWeight.w800,
                                fontSize: 13 * unit,
                                letterSpacing: 3 * unit,
                                height: 1.2,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
