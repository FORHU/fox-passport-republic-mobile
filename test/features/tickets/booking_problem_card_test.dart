import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/tickets/presentation/widgets/booking_problem_card.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/realtime/realtime_service.dart';
import 'package:flutter_template/shared/tickets/ticket.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Api extends Mock implements ApiService {}

Widget _app(_Api api, Ticket ticket) => ProviderScope(
      overrides: [
        apiServiceProvider.overrideWithValue(api),
        realtimeServiceProvider.overrideWithValue(null),
      ],
      child: MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: BookingProblemCard(ticket: ticket)),
      ),
    );

Ticket _ticket({String status = 'confirmed'}) => Ticket(
      id: 'booking-1',
      eventName: 'Garden event',
      startAt: DateTime(2026, 12, 29),
      endAt: DateTime(2026, 12, 30),
      status: status,
    );

void main() {
  testWidgets('shows no report card when the API returns 404', (tester) async {
    final api = _Api();
    when(
      () => api.get(ApiEndpoints.bookingProblems('booking-1')),
    ).thenThrow(const ServerException('Booking not found.', statusCode: 404));

    await tester.pumpWidget(_app(api, _ticket()));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('booking-problem-open')), findsNothing);
    expect(find.text('Problem with this booking?'), findsNothing);
  });

  testWidgets('shows the API refusal message after submit', (tester) async {
    final api = _Api();
    when(
      () => api.get(ApiEndpoints.bookingProblems('booking-1')),
    ).thenAnswer((_) async => {'data': <dynamic>[]});
    when(
      () => api.post(ApiEndpoints.bookingProblems('booking-1'), {
        'details': 'The venue was closed.',
      }),
    ).thenThrow(
      const ServerException(
        "Only a paid booking that wasn't cancelled can be reported.",
        statusCode: 409,
      ),
    );

    await tester.pumpWidget(_app(api, _ticket()));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('booking-problem-open')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('booking-problem-details')),
      'The venue was closed.',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('booking-problem-submit')));
    await tester.pumpAndSettle();

    expect(
      find.text("Only a paid booking that wasn't cancelled can be reported."),
      findsOneWidget,
    );
  });

  testWidgets('offers the report action for a completed booking', (
    tester,
  ) async {
    final api = _Api();
    when(
      () => api.get(ApiEndpoints.bookingProblems('booking-1')),
    ).thenAnswer((_) async => {'data': <dynamic>[]});

    await tester.pumpWidget(_app(api, _ticket(status: 'completed')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('booking-problem-open')), findsOneWidget);
  });
}
