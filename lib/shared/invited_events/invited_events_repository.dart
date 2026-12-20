import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/shared/invited_events/invited_event.dart';

/// The events read so far, and whether there are more.
class InvitedEvents extends Equatable {
  const InvitedEvents(this.items, {this.page = 1, this.totalPages = 1});

  final List<InvitedEvent> items;
  final int page;
  final int totalPages;

  bool get hasMore => page < totalPages;

  @override
  List<Object?> get props => [items, page, totalPages];
}

/// Reads the events the signed-in person is a guest at (api#844). Nothing is
/// kept on the phone: a guest taken off the list loses the event at once.
class InvitedEventsRepository {
  InvitedEventsRepository(this._api);

  final ApiService _api;

  Future<InvitedEvents> page(InvitedWhen when, int page) async {
    final Object? body;
    try {
      body = await _api.get(
        ApiEndpoints.bookingsInvited,
        query: {'when': when.name, 'page': page, 'limit': 20},
      );
    } on AppException catch (e) {
      // An API without the endpoint yet: no invitations to show.
      if (e is ServerException && e.statusCode == 404) {
        return const InvitedEvents([]);
      }
      rethrow;
    }
    final data = body is Map ? body['data'] : null;
    final pagination = body is Map ? body['pagination'] : null;
    final pages = pagination is Map ? pagination['totalPages'] : null;
    return InvitedEvents(
      [if (data is List) ...data.map(InvitedEvent.tryParse).nonNulls],
      page: page,
      totalPages: pages is int ? pages : 1,
    );
  }
}

final invitedEventsRepositoryProvider = Provider<InvitedEventsRepository>(
  (ref) => InvitedEventsRepository(ref.watch(apiServiceProvider)),
);

class InvitedEventsController extends AsyncNotifier<InvitedEvents> {
  InvitedEventsController(this.when);

  final InvitedWhen when;

  @override
  Future<InvitedEvents> build() async {
    // Another account has other invitations.
    final id = ref.watch(authControllerProvider.select((s) => s.user?.id));
    if (id == null) return const InvitedEvents([]);
    return ref.watch(invitedEventsRepositoryProvider).page(when, 1);
  }

  /// Adds the next page. Throws when it can't be read; what is shown stays.
  Future<void> loadMore() async {
    final now = state.asData?.value;
    if (now == null || !now.hasMore) return;
    final next = await ref
        .read(invitedEventsRepositoryProvider)
        .page(when, now.page + 1);
    // Read again meanwhile: the page belongs to a list no longer shown.
    if (!ref.mounted || state.asData?.value != now) return;
    state = AsyncData(
      InvitedEvents(
        [...now.items, ...next.items],
        page: next.page,
        totalPages: next.totalPages,
      ),
    );
  }
}

// The family type is long and adds nothing here, so it is left inferred.
// ignore: specify_nonobvious_property_types
final invitedEventsProvider = AsyncNotifierProvider.autoDispose
    .family<InvitedEventsController, InvitedEvents, InvitedWhen>(
  InvitedEventsController.new,
);
