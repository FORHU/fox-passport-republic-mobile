import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/navigation/root_navigator.dart';
import 'package:flutter_template/shared/payments/card_pay_sheet.dart';
import 'package:flutter_template/shared/payments/payment_gateway.dart';
import 'package:flutter_template/shared/payments/saved_cards.dart';

/// The two calls the payment sheet needs, so the gateway can be tested
/// without a phone.
abstract class PaymentSheetDriver {
  /// Prepares the sheet for [clientSecret].
  Future<void> prepare({
    required String clientSecret,
    required String merchantName,
  });

  /// Shows the sheet and waits. Returns when the payment is done; throws a
  /// [PaymentCancelled] when the person closed it, or an [AppException] with
  /// Stripe's own words when the card was refused.
  Future<void> present();

  /// Pays [clientSecret] with the card typed into Stripe's own card field
  /// on screen (no sheet). Stripe still shows the bank's check when the card
  /// asks for one. With [save], Stripe keeps the card for next time
  /// (api#879). Throws like [present].
  Future<void> confirmCard({required String clientSecret, bool save = false});

  /// Pays [clientSecret] with a card Stripe keeps for this person, by its id:
  /// nothing is typed. Stripe refuses a card that isn't theirs. Throws like
  /// [present].
  Future<void> confirmSavedCard({
    required String clientSecret,
    required String paymentMethodId,
  });
}

/// Stripe's payment sheet, through `flutter_stripe`.
class FlutterStripeSheet implements PaymentSheetDriver {
  const FlutterStripeSheet();

  @override
  Future<void> prepare({
    required String clientSecret,
    required String merchantName,
  }) async {
    try {
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: clientSecret,
          merchantDisplayName: merchantName,
          style: ThemeMode.dark,
        ),
      );
    } on StripeException catch (e) {
      throw ServerException(_words(e));
    }
  }

  @override
  Future<void> present() async {
    try {
      await Stripe.instance.presentPaymentSheet();
    } on StripeException catch (e) {
      if (e.error.code == FailureCode.Canceled) throw const PaymentCancelled();
      throw ServerException(_words(e));
    }
  }

  @override
  Future<void> confirmCard({required String clientSecret, bool save = false}) =>
      _confirm(
        clientSecret,
        const PaymentMethodParams.card(paymentMethodData: PaymentMethodData()),
        // Kept under the payer's Stripe customer, which the API put on the
        // payment (api#879).
        save
            ? const PaymentMethodOptions(
                setupFutureUsage: PaymentIntentsFutureUsage.OnSession,
              )
            : null,
      );

  @override
  Future<void> confirmSavedCard({
    required String clientSecret,
    required String paymentMethodId,
  }) =>
      _confirm(
        clientSecret,
        PaymentMethodParams.cardFromMethodId(
          paymentMethodData: PaymentMethodDataCardFromMethod(
            paymentMethodId: paymentMethodId,
          ),
        ),
        null,
      );

  Future<void> _confirm(
    String clientSecret,
    PaymentMethodParams data,
    PaymentMethodOptions? options,
  ) async {
    final PaymentIntent intent;
    try {
      intent = await Stripe.instance.confirmPayment(
        paymentIntentClientSecret: clientSecret,
        data: data,
        options: options,
      );
    } on StripeException catch (e) {
      if (e.error.code == FailureCode.Canceled) throw const PaymentCancelled();
      throw ServerException(_words(e));
    }
    // Succeeded, or taken and still settling: either way the API checks it
    // with Stripe before it confirms the booking.
    if (intent.status != PaymentIntentsStatus.Succeeded &&
        intent.status != PaymentIntentsStatus.Processing) {
      throw const ServerException('The payment did not go through.');
    }
  }

  static String _words(StripeException e) =>
      e.error.localizedMessage ??
      e.error.message ??
      'The payment did not go through.';
}

/// Takes a card payment with Stripe's payment sheet.
///
/// The API creates the payment and hands over its client secret; the sheet
/// takes the card. Nothing secret lives in the app: only Stripe's publishable
/// key, which is meant to be public.
class StripePaymentGateway implements PaymentGateway {
  const StripePaymentGateway({
    required this.merchantName,
    this.sheet = const FlutterStripeSheet(),
    this.hostContext = _rootContext,
  });

  final String merchantName;
  final PaymentSheetDriver sheet;
  final BuildContext? Function() hostContext;

  static BuildContext? _rootContext() => rootNavigatorKey.currentContext;

  @override
  Future<String> pay({
    required String? clientSecret,
    required num amount,
    required String currency,
  }) async {
    final secret = clientSecret;
    if (secret == null || secret.isEmpty) {
      // The API did not mint a payment: nothing to take a card for.
      throw const ServerException('The payment could not be started.');
    }
    // Android's app-owned CardField is not interactive. Keep the native sheet
    // as the new-card path for every Android payment flow, not only bookings.
    if (defaultTargetPlatform == TargetPlatform.android) {
      return payWithNativeSheet(
        clientSecret: secret,
        amount: amount,
        currency: currency,
      );
    }
    final host = hostContext();
    if (host != null && host.mounted) {
      await showCardPaySheet(
        host,
        amount: amount,
        currency: currency,
        confirm: (card) => confirmWith(secret, card),
      );
      return paymentIntentIdOf(secret);
    }
    return payWithNativeSheet(
      clientSecret: secret,
      amount: amount,
      currency: currency,
    );
  }

  /// Booking on Android uses Stripe's native sheet because its CardField is
  /// not interactive in the app-owned modal there. Other card flows keep the
  /// app-owned chooser through [pay].
  Future<String> payWithNativeSheet({
    required String? clientSecret,
    required num amount,
    required String currency,
  }) async {
    final secret = clientSecret;
    if (secret == null || secret.isEmpty) {
      throw const ServerException('The payment could not be started.');
    }
    await sheet.prepare(clientSecret: secret, merchantName: merchantName);
    await sheet.present();
    return paymentIntentIdOf(secret);
  }

  /// Like [pay], but with the [card] chosen on the screen (typed into a
  /// `CardField`, or saved) instead of opening the payment sheet.
  Future<String> payWithCardField({
    required String? clientSecret,
    CardChoice card = const NewCard(),
  }) async {
    final secret = clientSecret;
    if (secret == null || secret.isEmpty) {
      throw const ServerException('The payment could not be started.');
    }
    // Keep Android on Stripe's native form even when a caller uses the
    // card-choice API directly instead of [pay]. Saved cards still use their
    // selected payment method below.
    if (defaultTargetPlatform == TargetPlatform.android && card is NewCard) {
      await sheet.prepare(clientSecret: secret, merchantName: merchantName);
      await sheet.present();
      return paymentIntentIdOf(secret);
    }
    await confirmWith(secret, card);
    return paymentIntentIdOf(secret);
  }

  /// Pays [secret] with [card]: a saved one by its id, or the typed one,
  /// kept for next time when asked.
  Future<void> confirmWith(String secret, CardChoice card) => switch (card) {
        UseSavedCard(:final card) => sheet.confirmSavedCard(
            clientSecret: secret,
            paymentMethodId: card.id,
          ),
        NewCard(:final save) =>
          sheet.confirmCard(clientSecret: secret, save: save),
      };

  /// `pi_123_secret_abc` is the secret of payment `pi_123`.
  static String paymentIntentIdOf(String clientSecret) {
    final cut = clientSecret.indexOf('_secret_');
    return cut < 0 ? clientSecret : clientSecret.substring(0, cut);
  }
}
