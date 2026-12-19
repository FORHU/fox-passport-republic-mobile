import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/navigation/root_navigator.dart';
import 'package:flutter_template/shared/payments/card_pay_sheet.dart';
import 'package:flutter_template/shared/payments/payment_gateway.dart';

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
  /// asks for one. Throws like [present].
  Future<void> confirmCard({required String clientSecret});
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
  Future<void> confirmCard({required String clientSecret}) async {
    final PaymentIntent intent;
    try {
      intent = await Stripe.instance.confirmPayment(
        paymentIntentClientSecret: clientSecret,
        data: const PaymentMethodParams.card(
          paymentMethodData: PaymentMethodData(),
        ),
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

  /// Where [pay] shows its card sheet. With none (no app running), Stripe's
  /// own payment sheet takes the card instead.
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
    final host = hostContext();
    if (host != null && host.mounted) {
      // Our own sheet with Stripe's card field, like the Pay screen.
      await showCardPaySheet(
        host,
        amount: amount,
        currency: currency,
        confirm: () => sheet.confirmCard(clientSecret: secret),
      );
      return paymentIntentIdOf(secret);
    }
    await sheet.prepare(clientSecret: secret, merchantName: merchantName);
    await sheet.present();
    return paymentIntentIdOf(secret);
  }

  /// Like [pay], but takes the card already typed into a `CardField` on the
  /// screen instead of opening the payment sheet.
  Future<String> payWithCardField({required String? clientSecret}) async {
    final secret = clientSecret;
    if (secret == null || secret.isEmpty) {
      throw const ServerException('The payment could not be started.');
    }
    await sheet.confirmCard(clientSecret: secret);
    return paymentIntentIdOf(secret);
  }

  /// `pi_123_secret_abc` is the secret of payment `pi_123`.
  static String paymentIntentIdOf(String clientSecret) {
    final cut = clientSecret.indexOf('_secret_');
    return cut < 0 ? clientSecret : clientSecret.substring(0, cut);
  }
}
