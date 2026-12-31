import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/messages/data/photo_picker.dart';
import 'package:flutter_template/features/spaces/domain/appointment_models.dart';
import 'package:flutter_template/features/spaces/domain/event_detail.dart';
import 'package:flutter_template/features/spaces/domain/event_draft.dart';
import 'package:flutter_template/features/spaces/domain/listing_draft.dart';
import 'package:flutter_template/features/spaces/domain/partner_models.dart';
import 'package:flutter_template/features/spaces/domain/provider_kind.dart';
import 'package:flutter_template/features/spaces/domain/reschedule_preview.dart';
import 'package:flutter_template/features/spaces/domain/space_models.dart';
import 'package:flutter_template/features/spaces/domain/team_models.dart';
import 'package:flutter_template/features/spaces/domain/venue_detail.dart';
import 'package:flutter_template/features/spaces/domain/venue_draft.dart';
import 'package:flutter_template/shared/photos/media_picker.dart';

/// What the Venue and Event spaces read and do.
class SpacesRepository {
  SpacesRepository(this._api, this._userId);

  final ApiService _api;
  final String? _userId;

  /// Requests to confirm your venues in other people's events, those awaiting
  /// a reply first.
  Future<List<VenueRequest>> venueRequests() async {
    final body = await _api.get(ApiEndpoints.providerRequests);
    final rows = body is Map ? body['venues'] : null;
    if (rows is! List) {
      throw const FormatException('Requests response has no venues list');
    }
    final requests = [
      for (final row in rows)
        if (VenueRequest.tryParse(row) case final request?) request,
    ];
    // Stable: what needs a reply first, then the rest as the API gave them.
    return [
      ...requests.where((r) => r.needsReply),
      ...requests.where((r) => !r.needsReply),
    ];
  }

  /// Requests to confirm your gear (or your services) in other people's
  /// events, those awaiting a reply first.
  Future<List<VenueRequest>> supplyRequests(RequestKind kind) async {
    final body = await _api.get(ApiEndpoints.providerRequests);
    final rows = body is Map ? body['${kind.name}s'] : null;
    if (rows is! List) {
      throw FormatException('Requests response has no ${kind.name}s list');
    }
    final requests = [
      for (final row in rows)
        if (VenueRequest.tryParse(row, kind: kind) case final request?) request,
    ];
    return [
      ...requests.where((r) => r.needsReply),
      ...requests.where((r) => !r.needsReply),
    ];
  }

  /// Confirms or declines a request for your venue, gear or service.
  Future<void> reviewVenueRequest(
    String id, {
    required bool accept,
    RequestKind kind = RequestKind.venue,
    BookingDecline? decline,
  }) async {
    await _api.patch(ApiEndpoints.requestReview(id), {
      'type': kind.name,
      'action': accept ? 'confirm' : 'reject',
      // Why, for the Event Foxer (api#476); only on a decline.
      if (!accept && decline != null) ...decline.body,
    });
  }

  /// The person's upcoming booked events that lost a Supplier (it declined, a
  /// day was blocked, or gear or a service was taken down), and which one.
  Future<List<EventNeedingAttention>> eventsNeedingAttention() async {
    final body = await _api.get(ApiEndpoints.eventsNeedingAttention);
    final data = body is Map ? body['data'] : null;
    if (data is! List) {
      throw const FormatException('Needs-attention response is not a list');
    }
    return [
      for (final row in data)
        if (EventNeedingAttention.tryParse(row) case final e?) e,
    ];
  }

  /// One of the person's booked events with every Supplier on it. Throws when
  /// the event is not theirs or does not exist.
  Future<BookedEvent> bookedEvent(String eventId) async {
    final body = await _api.get(ApiEndpoints.bookedEvent(eventId));
    final event = BookedEvent.tryParse(body is Map ? body['data'] : null);
    if (event == null) {
      throw const FormatException('Booked event response has no event');
    }
    return event;
  }

  /// Leaves an event that is already booked (not a request still waiting for
  /// a reply). The event host and the citizen are told. The API refuses it once
  /// the booking is paid, and says so.
  Future<void> declineBookedItem(
    String id, {
    required RequestKind kind,
    DeclineCause cause = DeclineCause.other,
    BookingDecline? decline,
  }) async {
    await _api.patch(ApiEndpoints.requestReview(id), {
      'type': kind.name,
      'action': 'decline',
      'cause': (decline?.reason.cause ?? cause).name,
      // Why, for the Event Foxer (api#476).
      if (decline != null) ...decline.body,
    });
  }

  /// The event's host leaves a booking they cannot attend. Only an unpaid
  /// booking can be left; the API refuses a paid one and says so. The citizen
  /// and every Supplier on it are told.
  Future<void> declineAsHost(
    String bookingId, {
    DeclineCause cause = DeclineCause.other,
  }) async {
    await _api.post(ApiEndpoints.bookingDecline(bookingId), {
      'cause': cause.name,
    });
  }

  /// Listings of the same kind and category that are free on the event's
  /// dates and could replace the Supplier on line [transactionId].
  Future<List<ReplacementCandidate>> replacements(
    String transactionId, {
    required RequestKind kind,
  }) async {
    final body = await _api.get(
      ApiEndpoints.eventReplacements(transactionId),
      query: {'kind': kind.name},
    );
    final data = body is Map ? body['data'] : null;
    if (data is! List) {
      throw const FormatException('Replacements response is not a list');
    }
    return [
      for (final row in data)
        if (ReplacementCandidate.tryParse(row) case final c?) c,
    ];
  }

  /// Proposes [itemId] in place of the Supplier on line [transactionId]. The
  /// citizen is told and answers; nothing changes until they accept.
  Future<void> proposeReplacement(
    String transactionId, {
    required RequestKind kind,
    required String itemId,
  }) async {
    await _api.post(ApiEndpoints.eventReplace(transactionId), {
      'kind': kind.name,
      'itemId': itemId,
    });
  }

  /// What moving [eventId] to [startAt] would mean. The event keeps its
  /// length and price.
  Future<ReschedulePreview> previewReschedule(
    String eventId,
    DateTime startAt,
  ) async {
    final body = await _api.get(
      ApiEndpoints.eventReschedulePreview(eventId),
      query: {'startAt': startAt.toUtc().toIso8601String()},
    );
    final data = body is Map ? body['data'] : null;
    return ReschedulePreview.fromJson(
      data is Map ? data.cast<String, dynamic>() : const {},
    );
  }

  /// Proposes the new start; the citizen is told and accepts or declines.
  Future<void> proposeReschedule(
    String eventId,
    DateTime startAt, {
    String note = '',
  }) async {
    await _api.post(ApiEndpoints.eventReschedule(eventId), {
      'startAt': startAt.toUtc().toIso8601String(),
      if (note.trim().isNotEmpty) 'note': note.trim(),
    });
  }

  /// Takes back a proposal the citizen has not answered.
  Future<void> withdrawProposal(String proposalId) async {
    await _api.post(
      ApiEndpoints.eventEditProposalAnswer(proposalId, 'withdraw'),
    );
  }

  /// The gear the person lists. The API gives at most 50 at a time, so this
  /// asks page by page.
  Future<List<SpaceListing>> myAssets() =>
      _owned(ApiEndpoints.assets, 'assets');

  /// The services (and performances) the person lists.
  Future<List<SpaceListing>> myServices() =>
      _owned(ApiEndpoints.services, 'services');

  Future<List<SpaceListing>> _owned(String path, String key) async {
    if (_userId == null) return const [];
    const pageSize = 50;
    const maxPages = 40;
    final all = <SpaceListing>[];
    for (var page = 1; page <= maxPages; page++) {
      final body = await _api.get(
        path,
        query: {'ownerId': _userId, 'limit': pageSize, 'page': page},
      );
      final rows = body is Map ? body[key] ?? body['data'] : body;
      if (rows is! List) {
        throw const FormatException('Listings response is not a list');
      }
      all.addAll([
        for (final row in rows)
          if (SpaceListing.tryParse(row) case final l?) l,
      ]);
      final total = body is Map ? body['total'] : null;
      if (rows.length < pageSize || (total is int && all.length >= total)) {
        break;
      }
    }
    return all;
  }

  /// Every venue the person runs. The API gives at most 100 at a time, so this
  /// asks page by page until it has them all.
  Future<List<SpaceListing>> myVenues() async {
    if (_userId == null) return const [];
    const pageSize = 100;
    const maxPages = 20;
    final all = <SpaceListing>[];
    for (var page = 1; page <= maxPages; page++) {
      final body = await _api.get(
        ApiEndpoints.venues,
        query: {'hostId': _userId, 'limit': pageSize, 'page': page},
      );
      final rows = body is Map ? body['venues'] ?? body['data'] : body;
      if (rows is! List) {
        throw const FormatException('Listings response is not a list');
      }
      all.addAll([
        for (final row in rows)
          if (SpaceListing.tryParse(row) case final l?) l,
      ]);
      final total = body is Map ? body['total'] : null;
      // Done when a page comes up short, or the API says there are no more.
      if (rows.length < pageSize || (total is int && all.length >= total)) {
        break;
      }
    }
    return all;
  }

  /// Every event the person runs. The API gives at most 50 at a time, so this
  /// asks page by page until it has them all.
  Future<List<SpaceListing>> myEvents() async {
    if (_userId == null) return const [];
    const pageSize = 50;
    const maxPages = 40;
    final all = <SpaceListing>[];
    for (var page = 1; page <= maxPages; page++) {
      final body = await _api.get(
        ApiEndpoints.events,
        query: {'ownerId': _userId, 'limit': pageSize, 'page': page},
      );
      Object? rows;
      if (body is Map) {
        for (final key in const ['templates', 'eventTemplates', 'data']) {
          if (body[key] is List) {
            rows = body[key];
            break;
          }
        }
      } else if (body is List) {
        rows = body;
      }
      if (rows is! List) {
        throw const FormatException('Listings response is not a list');
      }
      all.addAll([
        for (final row in rows)
          if (SpaceListing.tryParse(row, cityKey: 'targetCity') case final l?)
            l,
      ]);
      final total = body is Map ? body['total'] : null;
      // Done when a page comes up short, or the API says there are no more.
      if (rows.length < pageSize || (total is int && all.length >= total)) {
        break;
      }
    }
    return all;
  }

  /// Totals and the latest payouts.
  Future<PayoutSummary> payouts({int limit = 60}) async {
    final body = await _api.get(
      ApiEndpoints.payoutsMe,
      query: {'limit': limit},
    );
    return PayoutSummary.fromJson(body);
  }

  /// Gear and service bookings that do not have a payout row yet.
  Future<List<UpcomingPayout>> upcomingPayouts() async {
    final body = await _api.get(ApiEndpoints.payoutsUpcoming);
    final data = body is Map ? body['data'] : null;
    if (data is! List) {
      throw const FormatException('Upcoming payouts response is not a list');
    }
    return [
      for (final row in data)
        if (UpcomingPayout.tryParse(row) case final payout?) payout,
    ];
  }

  Future<StripeStatus> stripeStatus() async {
    final body = await _api.get(ApiEndpoints.stripeStatus);
    return StripeStatus.fromJson(body);
  }

  /// The Event Foxer's one commission rate, in percent; null when the API
  /// does not send one.
  Future<num?> commissionPct() async {
    final body = await _api.get('${ApiEndpoints.profile}/commission');
    final data =
        body is Map && body['data'] is Map ? body['data'] as Map : body;
    final pct = data is Map ? data['commissionPct'] : null;
    return pct is num ? pct : null;
  }

  /// Sets it for every event they create. Booked events keep their rate.
  Future<void> setCommissionPct(num pct) =>
      _api.put('${ApiEndpoints.profile}/commission', {'commissionPct': pct});

  /// A single-use link to Stripe's payout setup form for the person's own
  /// account, which the API creates on the first call. Reads
  /// `{ data: { url } }`; throws [FormatException] without an https link.
  ///
  /// [returnToApp] asks for Stripe to send the person back to the app when
  /// they finish or the link expires (`client: mobile`, mobile#476), instead
  /// of to the web app's dashboard.
  Future<Uri> payoutSetupLink({bool returnToApp = false}) async {
    final body = await _api.post(
      ApiEndpoints.stripeOnboard,
      returnToApp ? const {'client': 'mobile'} : null,
    );
    final data =
        body is Map && body['data'] is Map ? body['data'] as Map : body;
    final url = data is Map ? data['url'] : null;
    final uri = url is String ? Uri.tryParse(url) : null;
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      throw const FormatException('Payout setup response has no link');
    }
    return uri;
  }

  /// Closes a day of a venue: nobody can book it until it is opened again.
  Future<void> blockDay(String venueId, DateTime day) async {
    await _api.post(ApiEndpoints.venueBlockedDates(venueId), {
      'date': _dateOnly(day),
    });
  }

  /// Opens a day that was closed.
  Future<void> unblockDay(String venueId, DateTime day) async {
    await _api.delete(ApiEndpoints.venueBlockedDate(venueId, _dateOnly(day)));
  }

  /// A venue's days for the year from [from] (mobile#506): those citizens
  /// booked, and those its owner closed. The API lists every unavailable day
  /// in `dates` and the closed ones again in `blockedDates`, as the web reads.
  Future<({Set<DateTime> booked, Set<DateTime> closed})> venueDays(
    String venueId,
    DateTime from,
  ) async {
    final body = await _api.get(
      ApiEndpoints.venueUnavailableDates(venueId),
      query: {
        'start': from.toUtc().toIso8601String(),
        'end': from.add(const Duration(days: 366)).toUtc().toIso8601String(),
      },
    );
    Set<DateTime> days(Object? list) => {
          if (list is List)
            for (final d in list)
              if (DateTime.tryParse('$d') case final parsed?)
                DateTime(parsed.year, parsed.month, parsed.day),
        };
    final map = body is Map ? body : const <String, Object?>{};
    final closed = days(map['blockedDates']);
    return (booked: days(map['dates']).difference(closed), closed: closed);
  }

  /// `YYYY-MM-DD` of a local calendar day, as the API takes it.
  static String _dateOnly(DateTime day) =>
      '${day.year.toString().padLeft(4, '0')}-'
      '${day.month.toString().padLeft(2, '0')}-'
      '${day.day.toString().padLeft(2, '0')}';

  /// The venue as saved, to edit.
  Future<VenueDetail> venueDetail(String id) async {
    final body = await _api.get(ApiEndpoints.venueById(id));
    final detail = VenueDetail.tryParse(body);
    if (detail == null) throw const FormatException('Venue response is bad');
    return detail;
  }

  /// Saves a new venue and returns its id. [submit] sends it for review;
  /// otherwise it stays a draft.
  Future<String> createVenue(VenueDraft draft, {required bool submit}) async {
    final body = await _api.post(
      ApiEndpoints.venueCreate,
      draft.toJson(status: submit ? 'pending' : 'draft'),
    );
    final venue = body is Map ? (body['venue'] ?? body['data']) : null;
    final id = venue is Map ? venue['id'] : null;
    if (id is! String) throw const FormatException('No id for the new venue');
    return id;
  }

  /// Saves changes. A live venue is sent without a status so it stays live.
  Future<void> updateVenue(
    String id,
    VenueDraft draft, {
    required bool live,
    required bool submit,
  }) async {
    final status = live ? null : (submit ? 'pending' : 'draft');
    await _api.put(ApiEndpoints.venueById(id), draft.toJson(status: status));
  }

  /// A service or a piece of gear as saved, to edit, with whether it is live.
  Future<({ListingDraft draft, String status})> listingDetail(
    ProviderKind kind,
    String id,
  ) async {
    final base = kind.isGear ? ApiEndpoints.assets : ApiEndpoints.services;
    final body = await _api.get('$base/${Uri.encodeComponent(id)}');
    final row = body is Map ? body[kind.isGear ? 'asset' : 'service'] : null;
    if (row is! Map) throw const FormatException('Listing response is bad');
    final json = row.cast<String, dynamic>();
    return (
      draft: ListingDraft.fromJson(json),
      status: json['status'] is String ? json['status'] as String : '',
    );
  }

  /// Saves a new service or piece of gear and returns its id. [submit] sends
  /// it for review; otherwise it stays a draft.
  Future<String> createListing(
    ProviderKind kind,
    ListingDraft draft, {
    required bool submit,
  }) async {
    final path = kind.isGear ? ApiEndpoints.assets : ApiEndpoints.services;
    final body = await _api.post(
      '$path/create',
      draft.toJson(kind, status: submit ? 'pending' : 'draft'),
    );
    final row = body is Map ? body[kind.isGear ? 'asset' : 'service'] : null;
    final id = row is Map ? row['id'] : null;
    if (id is! String) throw const FormatException('No id for the new listing');
    return id;
  }

  /// Saves changes. A live listing is sent without a status so it stays live.
  /// Photos are not sent: the API cannot change them after creating.
  Future<void> updateListing(
    ProviderKind kind,
    String id,
    ListingDraft draft, {
    required bool live,
    required bool submit,
  }) async {
    final base = kind.isGear ? ApiEndpoints.assets : ApiEndpoints.services;
    final status = live ? null : (submit ? 'pending' : 'draft');
    await _api.put(
      '$base/${Uri.encodeComponent(id)}',
      // The API replaces the photos when given some, and refuses none.
      draft.toJson(kind, status: status, withPhotos: draft.photos.isNotEmpty),
    );
  }

  /// Turns an approved listing on or off, sending only its status: gear goes
  /// between `available` and `archived`, a service between `available` and
  /// `paused`. The API refuses a listing that is not approved yet.
  Future<void> setListingStatus(
    ProviderKind kind,
    String id, {
    required bool on,
  }) async {
    final base = kind.isGear ? ApiEndpoints.assets : ApiEndpoints.services;
    final off = kind.isGear ? 'archived' : 'paused';
    await _api.put(
      '$base/${Uri.encodeComponent(id)}',
      {'status': on ? 'available' : off},
    );
  }

  /// Uploads a photo and returns the id the venue needs, with its url.
  Future<VenuePhoto> uploadVenuePhoto(PickedPhoto photo) async {
    final form = FormData.fromMap({
      'file': MultipartFile.fromBytes(photo.bytes, filename: photo.name),
    });
    final body = await _api.post(ApiEndpoints.uploadFile, form);
    final fileId = body is Map ? body['fileId'] : null;
    final url =
        body is Map ? (body['url'] ?? (body['file'] as Map?)?['url']) : null;
    if (fileId is! String || url is! String) {
      throw const FormatException('The upload came back without a file id');
    }
    return VenuePhoto(fileId: fileId, url: url);
  }

  /// Uploads a listing's video. The server checks it, makes it a short
  /// vertical clip with a poster, and refuses one over its length limit.
  Future<DraftVideo> uploadVideo(PickedMedia video) async {
    final form = FormData.fromMap({
      'file': MultipartFile.fromBytes(video.bytes, filename: video.name),
    });
    final body = await _api.post(ApiEndpoints.uploadFile, form);
    final fileId = body is Map ? body['fileId'] : null;
    final url = body is Map ? body['url'] : null;
    if (fileId is! String || url is! String) {
      throw const FormatException('The upload came back without a file id');
    }
    return DraftVideo(fileId: fileId, url: url);
  }

  /// Other venues' service areas, so a new one can avoid them.
  Future<List<VenueBoundary>> neighbourBoundaries({String? excludeId}) async {
    final body = await _api.get(
      ApiEndpoints.venueBoundaries,
      query: {if (excludeId != null) 'excludeId': excludeId},
    );
    final rows = body is Map ? body['boundaries'] : null;
    if (rows is! List) return const [];
    return [
      for (final row in rows)
        if (VenueBoundary.tryParse(row) case final b?) b,
    ];
  }

  Future<List<PlaceOption>> countries() =>
      _places(ApiEndpoints.locationCountries);

  Future<List<PlaceOption>> states(String countryCode) =>
      _places(ApiEndpoints.locationStates(countryCode));

  /// The barangays of a Philippine city, from its province's code and the
  /// city's name as `cities` lists it.
  Future<List<String>> barangays(
    String countryCode,
    String stateCode,
    String city,
  ) async {
    final body = await _api.get(
      ApiEndpoints.locationBarangays(countryCode),
      query: {'state': stateCode, 'city': city},
    );
    final rows = body is Map ? body['data'] : body;
    if (rows is! List) return const [];
    return [
      for (final row in rows)
        if ('$row'.trim().isNotEmpty) '$row'.trim(),
    ];
  }

  /// The cities of a country, or of one of its states.
  Future<List<String>> cities(String countryCode, {String? stateCode}) async {
    final body = await _api.get(
      ApiEndpoints.locationCities(countryCode),
      query: stateCode == null ? null : {'state': stateCode},
    );
    final rows = body is Map ? body['data'] : body;
    if (rows is! List) return const [];
    return [
      for (final row in rows)
        if ('$row'.trim().isNotEmpty) '$row'.trim(),
    ];
  }

  Future<List<PlaceOption>> _places(String path) async {
    final body = await _api.get(path);
    final rows = body is Map ? body['data'] : body;
    if (rows is! List) return const [];
    return [
      for (final row in rows)
        if (PlaceOption.tryParse(row) case final p?) p,
    ];
  }

  Future<List<CancellationPolicyOption>> cancellationPolicies() async {
    final body = await _api.get(ApiEndpoints.cancellationPolicies);
    final rows = body is Map ? body['data'] : body;
    if (rows is! List) return const [];
    return [
      for (final row in rows)
        if (CancellationPolicyOption.tryParse(row) case final p?) p,
    ];
  }

  /// Every venue partnership the person is in, as a Mayor and as an Event
  /// Foxer.
  Future<PartnerLists> partners() async {
    final body = await _api.get(ApiEndpoints.venueAffiliationsMine);
    return PartnerLists.fromJson(body);
  }

  /// An Event Foxer asks to run events at a venue. Its Mayor decides.
  Future<void> applyToVenue(String venueId) async {
    await _api.post(ApiEndpoints.venueAffiliationApply, {'venueId': venueId});
  }

  /// A Mayor asks an Event Foxer to host events at one of their venues. The
  /// Event Foxer decides.
  Future<void> inviteEventFoxer(String venueId, String eventFoxerId) async {
    await _api.post(ApiEndpoints.venueAffiliationInvite, {
      'venueId': venueId,
      'eventFoxerId': eventFoxerId,
    });
  }

  /// Approves an application (Mayor) or accepts an invitation (Event Foxer).
  Future<void> approvePartner(String id) async {
    await _api.patch(ApiEndpoints.venueAffiliationApprove(id));
  }

  /// Rejects an application or declines an invitation.
  Future<void> rejectPartner(String id, {String? reason}) async {
    await _api.patch(ApiEndpoints.venueAffiliationReject(id), {
      if (reason != null && reason.trim().isNotEmpty)
        'rejectionReason': reason.trim(),
    });
  }

  /// Takes back something the person started that is still waiting.
  Future<void> cancelPartner(String id) async {
    await _api.patch(ApiEndpoints.venueAffiliationCancel(id));
  }

  /// Ends an approved partnership. Only the Mayor can.
  Future<void> revokePartner(String id) async {
    await _api.delete(ApiEndpoints.venueAffiliation(id));
  }

  // ── Team: Organizers and Check-in Helpers ──────────────────────────────

  String _teamPath(TeamTarget target) => target.isEvent
      ? ApiEndpoints.eventTeam(target.id)
      : ApiEndpoints.venueTeam(target.id);

  /// The venues the person can build a team for.
  Future<List<TeamTarget>> teamVenues() async => [
        for (final v in await myVenues())
          TeamTarget(
            isEvent: false,
            id: v.id,
            name: v.name,
            detail: [v.city, v.status].whereType<String>().join(' · '),
          ),
      ];

  /// The events the person organizes that can still take a team. The API gives
  /// at most 50 at a time, so this asks page by page.
  Future<List<TeamTarget>> teamEvents() async {
    if (_userId == null) return const [];
    const pageSize = 50;
    const maxPages = 40;
    final all = <TeamTarget>[];
    for (var page = 1; page <= maxPages; page++) {
      final body = await _api.get(
        ApiEndpoints.organizerEvents,
        query: {'organizerId': _userId, 'limit': pageSize, 'page': page},
      );
      final rows = body is Map ? body['events'] ?? body['data'] : body;
      if (rows is! List) {
        throw const FormatException('Events response is not a list');
      }
      all.addAll([
        for (final row in rows)
          if (teamTargetFromEvent(row) case final t?) t,
      ]);
      final total = body is Map ? body['total'] : null;
      if (rows.length < pageSize ||
          (total is int && page * pageSize >= total)) {
        break;
      }
    }
    return all;
  }

  /// Everyone on the venue's or event's team, invited, asking, or past.
  Future<List<TeamMember>> team(TeamTarget target) async {
    final body = await _api.get(_teamPath(target));
    final rows = body is Map ? body['data'] : body;
    if (rows is! List) {
      throw const FormatException('Team response is not a list');
    }
    return [
      for (final row in rows)
        if (TeamMember.tryParse(row) case final m?) m,
    ];
  }

  /// Invites an Organizer (by email, or someone picked from the search), or
  /// adds a Check-in Helper by email. The API says why when it refuses.
  Future<void> appoint(
    TeamTarget target,
    TeamKind kind, {
    String? email,
    String? userId,
  }) async {
    await _api.post(_teamPath(target), {
      'kind': kind.api,
      if (userId != null) 'userId': userId else 'email': email?.trim(),
    });
  }

  /// Removes someone from the team, or withdraws an invitation.
  Future<void> removeFromTeam(TeamTarget target, String appointmentId) async {
    await _api
        .delete('${_teamPath(target)}/${Uri.encodeComponent(appointmentId)}');
  }

  /// Answers an Organizer's request to join.
  Future<void> answerTeamRequest(
    TeamTarget target,
    String appointmentId, {
    required bool accept,
  }) async {
    final id = Uri.encodeComponent(appointmentId);
    await _api.post(
      '${_teamPath(target)}/$id/${accept ? 'approve' : 'decline'}-request',
    );
  }

  /// Whether Organizers may ask to join this venue or event.
  Future<bool> acceptsOrganizerRequests(TeamTarget target) async {
    final body = await _api.get('${_teamPath(target)}/settings');
    final data = body is Map ? body['data'] : null;
    return data is Map && data['acceptsOrganizerRequests'] == true;
  }

  Future<void> setAcceptsOrganizerRequests(
    TeamTarget target, {
    required bool value,
  }) async {
    await _api.patch('${_teamPath(target)}/settings', {
      'acceptsOrganizerRequests': value,
    });
  }

  /// Approved Organizers matching a name or city.
  Future<List<OrganizerCard>> searchOrganizers(String query) async {
    final body = await _api.get(
      ApiEndpoints.organizerSearch,
      query: {'q': query.trim()},
    );
    final rows = body is Map ? body['data'] : body;
    if (rows is! List) return const [];
    return [
      for (final row in rows)
        if (OrganizerCard.tryParse(row) case final c?) c,
    ];
  }

  /// The invitations to help run a venue or event, and the teams the person
  /// is on, as an Organizer or a Check-in Helper.
  Future<List<MyAppointment>> myAppointments() async {
    final body = await _api.get(ApiEndpoints.appointmentsMine);
    final rows = body is Map ? body['data'] : null;
    if (rows is! List) return const [];
    return [
      for (final row in rows)
        if (MyAppointment.tryParse(row) case final a?) a,
    ];
  }

  /// Accepts or declines an invitation.
  Future<void> answerAppointment(String id, {required bool accept}) async {
    await _api.post(ApiEndpoints.appointmentAnswer(id, accept: accept), {});
  }

  /// The event as saved, to edit.
  Future<EventDetail> eventDetail(String id) async {
    final body = await _api.get(ApiEndpoints.eventById(id));
    final detail = EventDetail.tryParse(body);
    if (detail == null) throw const FormatException('Event response is bad');
    return detail;
  }

  /// One of the person's events with its package's standing (mobile#509),
  /// read fresh: the list endpoint is cached for a short time.
  Future<SpaceListing> eventStanding(String id) async {
    final body = await _api.get(ApiEndpoints.eventById(id));
    final raw = body is Map
        ? (body['template'] is Map ? body['template'] : body['data'] ?? body)
        : null;
    final listing = SpaceListing.tryParse(raw, cityKey: 'targetCity');
    if (listing == null || listing.package == null) {
      throw const FormatException('Event response is bad');
    }
    return listing;
  }

  /// Saves a new event as a draft and returns its id.
  Future<String> createEvent(EventDraft draft) async {
    final body = await _api.post(
      ApiEndpoints.events,
      draft.toJson(forCreate: true),
    );
    final created =
        body is Map ? (body['template'] ?? body['data'] ?? body) : null;
    final id = created is Map ? created['id'] : null;
    if (id is! String) throw const FormatException('No id for the new event');
    return id;
  }

  /// Saves changes to an event. Its status does not change.
  Future<void> updateEvent(String id, EventDraft draft) async {
    await _api.put(ApiEndpoints.eventById(id), draft.toJson());
  }

  /// Saves the map pin the host chose after the event left a private Place
  /// (api#840). Sent once it is off the Place, since the API ignores one sent
  /// earlier, and only when the API asks for it: an older API doesn't know
  /// `confirmPin`.
  Future<void> saveChosenPin(String id, EventDraft draft) async {
    final lat = draft.lat;
    final lng = draft.lng;
    if (draft.placeId != null || !draft.pinChosen) return;
    if (lat == null || lng == null) return;
    final res = await _api.get(ApiEndpoints.eventById(id));
    final template =
        res is Map && res['template'] is Map ? res['template'] as Map : res;
    if (template is! Map || template['needsNewPin'] != true) return;
    await _api.put(
      ApiEndpoints.eventById(id),
      {'lat': lat, 'lng': lng, 'confirmPin': true},
    );
  }

  /// Sends a draft for review. The API only allows it for a draft.
  Future<void> submitEvent(String id) async {
    await _api.post(ApiEndpoints.eventSubmit(id));
  }

  /// Makes the saved event's package match [items]: what was taken out is
  /// removed, what is new is attached (which asks its Supplier to join,
  /// api#459), and what the host made optional or required (compared with
  /// [before]) is updated in place, keeping its Supplier's answer. Each call
  /// is checked by the API (a venue needs an approved affiliation and a
  /// matching place), so a refusal is reported, not hidden.
  Future<List<PackageProblem>> syncEventPackage(
    String id,
    List<PackageItem> items, {
    List<PackageItem> before = const [],
    String? placeId,
  }) async {
    final problems = <PackageProblem>[];
    final current = await _api.get(ApiEndpoints.eventById(id));
    final template = current is Map
        ? (current['template'] is Map ? current['template'] : current) as Map
        : const <String, Object?>{};

    Set<String> ids(String key, String idKey) => {
          if (template[key] is List)
            for (final row in template[key] as List)
              if (row is Map && row[idKey] != null) '${row[idKey]}',
        };

    // A kept item whose optional flag changed is updated in place, so the
    // line and its Supplier's answer stay (api#459). Its price is always the
    // listing's own (#264 C6), so a price change has nothing to send.
    bool optionalChanged(PackageItem item) {
      final was = before.where((b) => b.id == item.id).firstOrNull;
      return was != null && was.isOptional != item.isOptional;
    }

    Future<void> run(PackageItem item, Future<void> Function() call) async {
      try {
        await call();
      } on AppException catch (e) {
        problems.add(PackageProblem(item.name, e.message));
      } on Object {
        problems.add(PackageProblem(item.name, ''));
      }
    }

    Future<void> setOptional(PackageItem item, String path) => run(
          item,
          () => _api.patch(path, {'isOptional': item.isOptional}),
        );

    // The venue, or one of the host's own Places: never both, so the one
    // going is taken off before the other is put on (the API refuses both).
    final venue = items.where((i) => i.isVenue).firstOrNull;
    final placeWas =
        template['placeId'] == null ? null : '${template['placeId']}';
    if (placeWas != null && placeWas != placeId) {
      await _api.delete(ApiEndpoints.eventPlace(id));
    }
    final venueIds = ids('templateVenues', 'venueId');
    for (final old in venueIds) {
      if (old != venue?.id) {
        await _api.delete(ApiEndpoints.eventVenue(id, old));
      }
    }
    if (placeId != null && placeId != placeWas) {
      try {
        await _api.put(ApiEndpoints.eventPlace(id), {'placeId': placeId});
      } on AppException catch (e) {
        // Shown as the line itself: the Place is not an item with a name.
        problems.add(PackageProblem(e.message, ''));
      }
    }
    // Every event has a venue (api#477): it is never optional, so its flag is
    // never sent as anything else.
    if (venue != null && !venueIds.contains(venue.id)) {
      await run(
        venue,
        () => _api.post(ApiEndpoints.eventVenues(id), {
          'venueId': venue.id,
          'agreedPrice': venue.price,
          'isOptional': false,
        }),
      );
    }

    // Assets, then services: remove what left, attach what is new or changed.
    final assets = [
      for (final i in items)
        if (!i.isVenue && !i.isService) i,
    ];
    final assetIds = ids('templateAssets', 'assetId');
    for (final old in assetIds) {
      final kept = assets.where((a) => a.id == old).firstOrNull;
      if (kept == null) {
        await _api.delete(ApiEndpoints.eventAsset(id, old));
      } else if (optionalChanged(kept)) {
        await setOptional(kept, ApiEndpoints.eventAsset(id, old));
      }
    }
    for (final asset in assets) {
      if (!assetIds.contains(asset.id)) {
        await run(
          asset,
          () => _api.post(ApiEndpoints.eventAssets(id), {
            'assetId': asset.id,
            'quantity': 1,
            'agreedPrice': asset.price,
            'isOptional': asset.isOptional,
          }),
        );
      }
    }

    final services = [
      for (final i in items)
        if (i.isService) i,
    ];
    final serviceIds = ids('templateServices', 'serviceId');
    for (final old in serviceIds) {
      final kept = services.where((s) => s.id == old).firstOrNull;
      if (kept == null) {
        await _api.delete(ApiEndpoints.eventService(id, old));
      } else if (optionalChanged(kept)) {
        await setOptional(kept, ApiEndpoints.eventService(id, old));
      }
    }
    for (final service in services) {
      if (!serviceIds.contains(service.id)) {
        await run(
          service,
          () => _api.post(ApiEndpoints.eventServices(id), {
            'serviceId': service.id,
            'agreedPrice': service.price,
            'isOptional': service.isOptional,
          }),
        );
      }
    }
    return problems;
  }

  /// Live venues to put in an event, searched by name or town. Their access
  /// for the host is worked out by the caller.
  Future<({List<PackageItem> items, int total})> venueChoices({
    String query = '',
    int page = 1,
  }) async {
    final body = await _api.get(
      ApiEndpoints.venues,
      query: {
        'limit': 50,
        'page': page,
        if (query.trim().isNotEmpty) 'search': query.trim(),
      },
    );
    final rows = body is Map ? (body['venues'] ?? body['data']) : body;
    final items = <PackageItem>[
      if (rows is List)
        for (final row in rows)
          // Only a live venue can be offered.
          if (row is Map && row['status'] == 'available')
            if (packageItemFromVenue(row, access: VenueAccess.none)
                case final v?)
              v,
    ];
    final total = body is Map && body['total'] is int
        ? body['total'] as int
        : items.length;
    return (items: items, total: total);
  }

  /// Assets to put in an event (talent, equipment, and some services).
  Future<({List<PackageItem> items, int total})> assetChoices({
    int page = 1,
  }) =>
      _supplies(ApiEndpoints.assets, 'assets', page, packageItemFromAsset);

  /// Services to put in an event (performers and other services).
  Future<({List<PackageItem> items, int total})> serviceChoices({
    int page = 1,
  }) =>
      _supplies(
        ApiEndpoints.services,
        'services',
        page,
        packageItemFromService,
      );

  Future<({List<PackageItem> items, int total})> _supplies(
    String path,
    String key,
    int page,
    PackageItem? Function(Object? row) parse,
  ) async {
    final body = await _api.get(path, query: {'limit': 50, 'page': page});
    final rows = body is Map ? (body[key] ?? body['data']) : body;
    final items = <PackageItem>[
      if (rows is List)
        for (final row in rows)
          if (parse(row) case final item?) item,
    ];
    final total = body is Map && body['total'] is int
        ? body['total'] as int
        : items.length;
    return (items: items, total: total);
  }

  /// Checks a citizen in by their personal code (api#605). `eventId` is sent
  /// once the door knows which event; `changeAnswer` is a declined guest's yes.
  Future<DoorScanResult> checkInPerson(
    String personalCode, {
    String? eventId,
    bool changeAnswer = false,
  }) async {
    final body = await _api.patch(ApiEndpoints.bookingCheckInPerson, {
      'personalCode': personalCode,
      if (eventId != null) 'eventId': eventId,
      if (changeAnswer) 'changeAnswer': true,
    });
    return DoorScanResult.fromJson(body);
  }
}

final spacesRepositoryProvider = Provider<SpacesRepository>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  return SpacesRepository(ref.watch(apiServiceProvider), userId);
});

final FutureProvider<List<VenueRequest>> venueRequestsProvider =
    FutureProvider.autoDispose<List<VenueRequest>>(
  (ref) => ref.watch(spacesRepositoryProvider).venueRequests(),
);

// The family type is not exported by flutter_riverpod, so it is inferred.
// ignore: specify_nonobvious_property_types
final supplyRequestsProvider =
    FutureProvider.autoDispose.family<List<VenueRequest>, RequestKind>(
  (ref, kind) => ref.watch(spacesRepositoryProvider).supplyRequests(kind),
);

final FutureProvider<List<SpaceListing>> myAssetsProvider =
    FutureProvider.autoDispose<List<SpaceListing>>(
  (ref) => ref.watch(spacesRepositoryProvider).myAssets(),
);

final FutureProvider<List<SpaceListing>> myServicesProvider =
    FutureProvider.autoDispose<List<SpaceListing>>(
  (ref) => ref.watch(spacesRepositoryProvider).myServices(),
);

final FutureProvider<List<SpaceListing>> myVenuesProvider =
    FutureProvider.autoDispose<List<SpaceListing>>(
  (ref) => ref.watch(spacesRepositoryProvider).myVenues(),
);

/// Booked events that need a replacement Supplier.
final FutureProvider<List<EventNeedingAttention>>
    eventsNeedingAttentionProvider =
    FutureProvider.autoDispose<List<EventNeedingAttention>>(
  (ref) => ref.watch(spacesRepositoryProvider).eventsNeedingAttention(),
);

/// One booked event with its Suppliers.
// The family type is long and adds nothing here, so it is left inferred.
// ignore: specify_nonobvious_property_types
final bookedEventProvider =
    FutureProvider.autoDispose.family<BookedEvent, String>(
  (ref, eventId) => ref.watch(spacesRepositoryProvider).bookedEvent(eventId),
);

/// What could replace one Supplier, keyed by its line and kind.
// The family type is long and adds nothing here, so it is left inferred.
// ignore: specify_nonobvious_property_types
final replacementsProvider = FutureProvider.autoDispose
    .family<List<ReplacementCandidate>, (String, RequestKind)>(
  (ref, key) =>
      ref.watch(spacesRepositoryProvider).replacements(key.$1, kind: key.$2),
);

final FutureProvider<List<SpaceListing>> myEventsProvider =
    FutureProvider.autoDispose<List<SpaceListing>>(
  (ref) => ref.watch(spacesRepositoryProvider).myEvents(),
);

/// One event and where its package stands, by id (mobile#509).
// The family type is long and adds nothing here, so it is left inferred.
// ignore: specify_nonobvious_property_types
final packageStandingProvider =
    FutureProvider.autoDispose.family<SpaceListing, String>(
  (ref, id) => ref.watch(spacesRepositoryProvider).eventStanding(id),
);

final FutureProvider<PayoutSummary> payoutsProvider =
    FutureProvider.autoDispose<PayoutSummary>(
  (ref) => ref.watch(spacesRepositoryProvider).payouts(),
);

final FutureProvider<List<UpcomingPayout>> upcomingPayoutsProvider =
    FutureProvider.autoDispose<List<UpcomingPayout>>(
  (ref) => ref.watch(spacesRepositoryProvider).upcomingPayouts(),
);

/// The Event Foxer's commission rate; a failure reads as "unknown" so a card
/// that shows it still draws.
final FutureProvider<num?> commissionPctProvider =
    FutureProvider.autoDispose<num?>((ref) async {
  try {
    return await ref.watch(spacesRepositoryProvider).commissionPct();
  } on Object {
    return null;
  }
});

final FutureProvider<StripeStatus> stripeStatusProvider =
    FutureProvider.autoDispose<StripeStatus>(
  (ref) => ref.watch(spacesRepositoryProvider).stripeStatus(),
);

final FutureProvider<PartnerLists> partnersProvider =
    FutureProvider.autoDispose<PartnerLists>(
  (ref) => ref.watch(spacesRepositoryProvider).partners(),
);

/// How many partnerships on one side wait for the person's answer, for badges.
// The family type is not exported by flutter_riverpod, so it is inferred.
// ignore: specify_nonobvious_property_types
final partnersWaitingProvider =
    Provider.autoDispose.family<int, PartnerSide>((ref, side) {
  final lists = ref.watch(partnersProvider).asData?.value;
  if (lists == null) return 0;
  return lists.forSide(side).where((p) => p.awaitingMe).length;
});

final FutureProvider<List<TeamTarget>> teamVenuesProvider =
    FutureProvider.autoDispose<List<TeamTarget>>(
  (ref) => ref.watch(spacesRepositoryProvider).teamVenues(),
);

final FutureProvider<List<TeamTarget>> teamEventsProvider =
    FutureProvider.autoDispose<List<TeamTarget>>(
  (ref) => ref.watch(spacesRepositoryProvider).teamEvents(),
);

// The family types are not exported by flutter_riverpod, so they are inferred.
// ignore: specify_nonobvious_property_types
final teamProvider =
    FutureProvider.autoDispose.family<List<TeamMember>, TeamTarget>(
  (ref, target) => ref.watch(spacesRepositoryProvider).team(target),
);

// Same as above: the family type is inferred.
// ignore: specify_nonobvious_property_types
final teamAcceptsRequestsProvider =
    FutureProvider.autoDispose.family<bool, TeamTarget>(
  (ref, target) =>
      ref.watch(spacesRepositoryProvider).acceptsOrganizerRequests(target),
);

// Same as above: the family type is inferred.
// ignore: specify_nonobvious_property_types
final organizerSearchProvider =
    FutureProvider.autoDispose.family<List<OrganizerCard>, String>(
  (ref, query) => ref.watch(spacesRepositoryProvider).searchOrganizers(query),
);

final FutureProvider<List<MyAppointment>> myAppointmentsProvider =
    FutureProvider.autoDispose<List<MyAppointment>>(
  (ref) => ref.watch(spacesRepositoryProvider).myAppointments(),
);
