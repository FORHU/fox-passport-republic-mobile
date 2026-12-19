import 'dart:math' as math;

import 'package:flutter_template/shared/location/area.dart';
import 'package:flutter_template/shared/tickets/ticket.dart';

/// Straight-line distance in km from the person's area point to the event;
/// null when either spot is unknown. A guide, not a route.
double? ticketDistanceKm(AreaFilter from, Ticket ticket) {
  if (!from.hasPoint || !ticket.hasPin) return null;
  const earthKm = 6371.0;
  double rad(double d) => d * math.pi / 180;
  final dLat = rad(ticket.lat! - from.lat!);
  final dLng = rad(ticket.lng! - from.lng!);
  final a = math.pow(math.sin(dLat / 2), 2) +
      math.cos(rad(from.lat!)) *
          math.cos(rad(ticket.lat!)) *
          math.pow(math.sin(dLng / 2), 2);
  return 2 * earthKm * math.asin(math.sqrt(a));
}
