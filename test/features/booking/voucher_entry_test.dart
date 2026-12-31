import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/config/app_config.dart';
import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/domain/entities/user_entity.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/booking/data/booking_repository.dart';
import 'package:flutter_template/features/booking/data/item_booking_repository.dart';
import 'package:flutter_template/features/booking/presentation/pages/booking_flow_page.dart';
import 'package:flutter_template/features/booking/presentation/pages/item_booking_page.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/catalog/catalog_item.dart';
import 'package:flutter_template/shared/events/event_package.dart';
import 'package:flutter_template/shared/tickets/tickets_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockApi extends Mock implements ApiService {}

class _Session extends AuthController {
  @override
  AuthState build() => const AuthState(
        user: UserEntity(id: 'me', email: 'a@b.co', name: 'Ada'),
      );
}

const _venue = CatalogItem(
  id: 'v1',
  kind: CatalogKind.venues,
  title: 'Sky Hall',
  capacity: 50,
  price: 1000,
  billingRate: 'daily',
);
const _gear = CatalogItem(
  id: 'g1',
  kind: CatalogKind.gear,
  title: 'Speaker',
  price: 1000,
  billingRate: 'daily',
);

/// Prices ₱1,000 at 5%, and ₱100 less with SAVE until [refuse] is set.
class _Prices {
  String? refuse;
  final sent = <String?>[];

  Map<String, Object?> answer(Map<String, dynamic>? query) {
    final code = query?['voucherCode'] as String?;
    sent.add(code);
    if (code != null && (code != 'SAVE' || refuse != null)) {
      throw ServerException(
        refuse ?? 'Invalid or inactive voucher code.',
        statusCode: 400,
      );
    }
    final off = code == null ? 0 : 100;
    return {
      'data': {
        'itemsTotal': 1000,
        'discountAmount': off,
        'platformFeeAmount': (1000 - off) * 0.05,
        'totalAmount': (1000 - off) * 1.05,
        'periods': 1,
      },
    };
  }
}

void main() {
  late _MockApi api;
  late _Prices prices;

  setUp(() {
    AppConfig.instance = const AppConfig.prod();
    api = _MockApi();
    prices = _Prices();
    when(() => api.get(any(), query: any(named: 'query')))
        .thenAnswer((i) async {
      final path = i.positionalArguments.first as String;
      if (path.contains('price-preview')) {
        return prices.answer(
          i.namedArguments[#query] as Map<String, dynamic>?,
        );
      }
      return const <String, Object?>{};
    });
    when(() => api.get(any())).thenAnswer((_) async => <String, Object?>{});
  });

  Future<void> open(WidgetTester tester, Widget page) async {
    tester.view
      ..physicalSize = const Size(800, 2400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          bookingRepositoryProvider
              .overrideWithValue(BookingRepository(api, StubPaymentGateway())),
          itemBookingRepositoryProvider.overrideWithValue(
            ItemBookingRepository(api, StubPaymentGateway()),
          ),
          authControllerProvider.overrideWith(_Session.new),
          upcomingTicketsProvider.overrideWith((ref) async => const []),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: page,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> toReview(WidgetTester tester) async {
    await tester.tap(find.byIcon(Icons.chevron_right_rounded).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('28').first);
    await tester.pumpAndSettle();
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.widgetWithText(ElevatedButton, 'Next').last);
      await tester.pumpAndSettle();
    }
  }

  Future<void> enter(WidgetTester tester, String code) async {
    await tester.tap(find.byKey(const Key('voucher-add')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('voucher-code')), code);
    await tester.pump();
    await tester.tap(find.byKey(const Key('voucher-apply')));
    await tester.pumpAndSettle();
  }

  for (final (name, page) in [
    ('a venue', const BookingFlowPage(venue: _venue)),
    ('gear', const ItemBookingPage(item: _gear)),
  ]) {
    testWidgets('$name takes a voucher, and it can be removed', (tester) async {
      await open(tester, page);
      await toReview(tester);
      expect(find.text('₱1,050'), findsWidgets);

      // Typed in small letters with a space, as from a message.
      await enter(tester, 'sa ve');
      expect(prices.sent.last, 'SAVE');
      expect(find.text('Voucher (SAVE)'), findsOneWidget);
      expect(find.text('-₱100'), findsOneWidget);
      expect(find.text('₱945'), findsWidgets);

      await tester.tap(find.byKey(const Key('voucher-remove')));
      await tester.pumpAndSettle();
      expect(prices.sent.last, isNull);
      expect(find.text('₱1,050'), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('$name keeps its price when a code is refused', (tester) async {
      await open(tester, page);
      await toReview(tester);
      await enter(tester, 'NOPE');

      // The sheet stays open and says why.
      expect(find.text('Invalid or inactive voucher code.'), findsOneWidget);
      expect(find.byKey(const Key('voucher-code')), findsOneWidget);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(find.text('₱1,050'), findsWidgets);
      expect(find.text('Voucher (NOPE)'), findsNothing);
    });
  }

  testWidgets('a code that no longer holds is dropped, with the reason', (
    tester,
  ) async {
    await open(tester, const BookingFlowPage(venue: _venue));
    await toReview(tester);
    await enter(tester, 'SAVE');
    prices.refuse = 'Voucher has expired.';

    // Back to the guests and on to Review: the price is asked again.
    await tester.tap(find.byIcon(Icons.arrow_back_rounded).first);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Next').last);
    await tester.pumpAndSettle();

    expect(find.text('Voucher has expired.'), findsOneWidget);
    expect(find.text('₱1,050'), findsWidgets);
    expect(find.byKey(const Key('voucher-add')), findsOneWidget);
  });

  testWidgets('an event package offers no voucher', (tester) async {
    await open(
      tester,
      const BookingFlowPage(
        venue: _venue,
        package: EventPackage(
          id: 'p1',
          name: 'Social Night',
          estimatedTotal: 10500,
          platformFeeAmount: 500,
          isSample: true,
        ),
      ),
    );
    await toReview(tester);
    expect(find.text('₱10,500'), findsWidgets);
    expect(find.byKey(const Key('voucher-add')), findsNothing);
  });

  test('the price previews are the ones this test answers', () {
    expect(ApiEndpoints.venuePricePreview, contains('price-preview'));
  });
}
