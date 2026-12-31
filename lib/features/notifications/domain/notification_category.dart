/// The tabs of the notifications page (mobile#587). Each notification belongs
/// to exactly one of these, worked out from its `type` on the phone, so the
/// API needs no change and a new type still lands somewhere ([account]).
///
/// [all] is the tab that shows everything; no notification has it as its own
/// category.
enum NotificationCategory {
  all,
  invitations,
  bookings,
  payments,
  messages,
  social,
  account;

  /// True when a notification in [category] belongs on this tab.
  bool includes(NotificationCategory category) =>
      this == all || this == category;
}

/// Invitations: a guest asked to an event and the host hearing their answer,
/// a package or a venue affiliation offered to someone.
const _invitationTypes = {
  'booking_invitation',
  'booking_invitation_accepted',
  'booking_invitation_declined',
  'booking_invitation_claim',
  'booking_invitation_claim_approved',
  'booking_invitation_claim_declined',
  'package_invite',
  'package_invite_reminder',
  'package_invite_expired',
  'venue_affiliation_invited',
};

/// Money: reminders to pay, payouts, and the investment and funding flow.
const _paymentTypes = {
  'payment_reminder',
  'payout',
  'public_event_pay_lapsed',
  'financial_capital',
  'funding_request_answered',
  'sponsorship_cancelled',
};

/// Role and ID decisions, studio and venue-affiliation decisions, and notices
/// from FoxPassport itself.
const _accountTypes = {
  'system',
  'partner_announcement',
  'venue_affiliation_applied',
  'venue_affiliation_approved',
  'venue_affiliation_rejected',
  'venue_affiliation_cancelled',
  'venue_affiliation_revoked',
};

/// The category of a notification of [type]. Total: a type the app doesn't
/// know is an [NotificationCategory.account] notice, so it is never lost.
NotificationCategory categoryOfType(String type) {
  final t = type.toLowerCase();
  if (_invitationTypes.contains(t)) return NotificationCategory.invitations;
  if (_paymentTypes.contains(t) ||
      t.startsWith('payment') ||
      t.startsWith('payout') ||
      t.startsWith('refund') ||
      t.startsWith('invoice') ||
      t.startsWith('investment_')) {
    return NotificationCategory.payments;
  }
  if (t.startsWith('message')) return NotificationCategory.messages;
  if (t.startsWith('feed:') ||
      t == 'new_follower' ||
      t.startsWith('follow_request')) {
    return NotificationCategory.social;
  }
  if (_accountTypes.contains(t) ||
      t.startsWith('role_request') ||
      t.startsWith('identity_verification') ||
      t.startsWith('submission_')) {
    return NotificationCategory.account;
  }
  // Everything about an event, a booking, a match or a package application.
  if (t.startsWith('booking_') ||
      t.startsWith('event_') ||
      t.startsWith('public_event_') ||
      t.startsWith('match_') ||
      t.startsWith('package_') ||
      t.startsWith('marketplace_') ||
      t == 'reschedule' ||
      t == 'supplier_declined' ||
      t == 'waitlist_spot_available' ||
      t == 'waitlist_hold_ended') {
    return NotificationCategory.bookings;
  }
  return NotificationCategory.account;
}
