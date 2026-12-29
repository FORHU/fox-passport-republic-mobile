import 'package:flutter_template/features/spaces/presentation/widgets/payout_wait_text.dart';
import 'package:flutter_template/l10n/generated/app_localizations_en.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final l10n = AppLocalizationsEn();
  const locale = 'en_US';
  final eligibleAt = DateTime(2030, 2, 3, 14);

  test('uses the Web wording for every API delay reason', () {
    expect(
      payoutWaitText(
        l10n,
        eligibleAt: eligibleAt,
        delayReason: 'booking_disputed',
        onHold: false,
        locale: locale,
      ),
      l10n.payoutWaitBookingDisputed,
    );
    expect(
      payoutWaitText(
        l10n,
        eligibleAt: eligibleAt,
        delayReason: 'payment_disputed',
        onHold: false,
        locale: locale,
      ),
      l10n.payoutWaitPaymentDisputed,
    );
    expect(
      payoutWaitText(
        l10n,
        eligibleAt: eligibleAt,
        delayReason: 'refund_pending',
        onHold: false,
        locale: locale,
      ),
      l10n.payoutWaitRefundPending,
    );
    expect(
      payoutWaitText(
        l10n,
        eligibleAt: eligibleAt,
        delayReason: 'agreement_disputed',
        onHold: false,
        locale: locale,
      ),
      l10n.payoutWaitAgreementDisputed,
    );
    expect(
      payoutWaitText(
        l10n,
        eligibleAt: eligibleAt,
        delayReason: 'booking_not_over',
        onHold: false,
        locale: locale,
      ),
      l10n.payoutWaitBookingNotOver('Feb 3, 2030, 2:00 PM'),
    );
    expect(
      payoutWaitText(
        l10n,
        eligibleAt: eligibleAt,
        delayReason: 'protection_period',
        onHold: false,
        locale: locale,
      ),
      l10n.payoutWaitProtectionPeriod('Feb 3, 2030, 2:00 PM'),
    );
    expect(
      payoutWaitText(
        l10n,
        eligibleAt: null,
        delayReason: 'booking_not_completed',
        onHold: false,
        locale: locale,
      ),
      l10n.payoutWaitBookingNotCompleted,
    );
  });

  test('hold has the Web copy and takes precedence over a delay reason', () {
    expect(
      payoutWaitText(
        l10n,
        eligibleAt: eligibleAt,
        delayReason: 'agreement_disputed',
        onHold: true,
        locale: locale,
      ),
      l10n.payoutWaitOnHold,
    );
  });

  test('a missing delay does not invent a date or a reason', () {
    expect(
      payoutWaitText(
        l10n,
        eligibleAt: eligibleAt,
        delayReason: null,
        onHold: false,
        locale: locale,
      ),
      isNull,
    );
  });
}
