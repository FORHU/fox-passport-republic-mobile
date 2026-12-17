// The doc tables below list schema members and are wider than a line.
// ignore_for_file: lines_longer_than_80_chars

/// Form-field validators — a **line-for-line mirror of the web app's zod
/// schemas** (`fox-passport-republic-app/src/shared/lib/schema.ts`), so the same
/// input is accepted or refused, with the same message, on web and on mobile.
///
/// Each returns `null` when valid, else the message to show under the field.
/// When the web schema changes, change this file with it. The one exception is
/// [signupName], which accepts accented letters the web refuses.
///
/// | Web schema | Mirrored by |
/// |---|---|
/// | `loginSchema` | [loginEmail], [loginPassword] |
/// | `signupSchema` | [signupName], [signupEmail], [signupUsername],
///   [signupPassword], [signupConfirmPassword] |
/// | `forgotPasswordSchema` | [forgotEmail] |
/// | `resetPasswordSchema` | [otpCode], [resetNewPassword],
///   [resetConfirmPassword] |
/// | `verifyEmailSchema` | [otpCode] |
class Validators {
  Validators._();

  /// zod v4's `z.email()` pattern, verbatim.
  static final RegExp _zodEmail = RegExp(
    r"^(?!\.)(?!.*\.\.)([A-Za-z0-9_'+\-\.]*)[A-Za-z0-9_+-]@([A-Za-z0-9][A-Za-z0-9\-]*\.)+[A-Za-z]{2,}$",
  );

  /// Letters of any alphabet (with their accents), spaces, apostrophes and
  /// hyphens. This is the one rule that departs from the web schema
  /// (`/^[A-Za-z\s'-]+$/`, ASCII only), which refuses real names such as
  /// José, Zoë or Peña. The API accepts any name, so mobile does not copy it.
  static final RegExp _nameLetters = RegExp(
    r"^[\p{L}\p{M}\s'’-]+$",
    unicode: true,
  );

  /// A browser strips leading and trailing whitespace from an
  /// `<input type="email">` before the form sees it; do the same.
  static bool _isEmail(String? value) =>
      _zodEmail.hasMatch((value ?? '').trim());

  // ── Log in (`loginSchema`) ─────────────────────────────────────────────

  static String? loginEmail(String? value) =>
      _isEmail(value) ? null : 'Please enter a valid email address';

  /// `z.string().min(1)`: presence only, so older accounts can still sign in.
  static String? loginPassword(String? value) =>
      (value ?? '').isEmpty ? 'Please enter your password' : null;

  // ── Sign up (`signupSchema`) ───────────────────────────────────────────

  /// `min(1, "Name is required")` then `/^[A-Za-z\s'-]+$/`
  /// ("Name can only contain letters").
  static String? signupName(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Name is required';
    if (!_nameLetters.hasMatch(v)) return 'Name can only contain letters';
    return null;
  }

  /// The API's longest name part (`NAME_PART_MAX`, api#817).
  static const namePartMax = 32;

  /// First name at sign-up (api#817): required, letters as [signupName].
  static String? firstName(String? value) =>
      _namePart(value, required: 'First name is required');

  /// Middle name: optional, the same letters when given.
  static String? middleName(String? value) => _namePart(value);

  /// Last name: required.
  static String? lastName(String? value) =>
      _namePart(value, required: 'Last name is required');

  static String? _namePart(String? value, {String? required}) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return required;
    if (v.length > namePartMax) {
      return 'Use $namePartMax characters or fewer';
    }
    if (!_nameLetters.hasMatch(v)) return 'Name can only contain letters';
    return null;
  }

  static String? signupEmail(String? value) =>
      _isEmail(value) ? null : 'Invalid email address';

  /// `min(3)`.
  static String? signupUsername(String? value) {
    final v = value ?? '';
    if (v.length < 3) return 'Username must be at least 3 characters';
    return null;
  }

  /// The API's username rule (`src/utils/username.ts`, keep them in step):
  /// 3–30 letters, numbers, dots and underscores, checked after trimming and
  /// lowercasing, the way the API saves it. Account setup (api#419) uses it.
  static String? username(String? value) {
    final v = (value ?? '').trim().toLowerCase();
    if (v.isEmpty) return 'Username is required';
    if (v.length < 3 || v.length > 30) {
      return 'Usernames need 3–30 characters.';
    }
    if (!RegExp(r'^[a-z0-9._]+$').hasMatch(v)) {
      return 'Usernames can only use letters, numbers, dots and underscores.';
    }
    return null;
  }

  /// The one password policy, the API's `src/utils/password-policy.ts` (keep
  /// them in step): 12 to 128 characters, an upper-case letter, a lower-case
  /// letter, a digit and a special character (anything but a letter, digit or
  /// whitespace). The first rule that fails is the one reported, in this order.
  /// Sign-up, change password and reset all use it, so they cannot disagree.
  static const passwordMinLength = 12;
  static const passwordMaxLength = 128;

  static String? _passwordPolicy(String? value, String emptyMessage) {
    final v = value ?? '';
    if (v.isEmpty) return emptyMessage;
    if (v.length < passwordMinLength) {
      return 'Password must be at least $passwordMinLength characters';
    }
    if (v.length > passwordMaxLength) {
      return 'Password must be at most $passwordMaxLength characters';
    }
    if (!RegExp('[A-Z]').hasMatch(v)) {
      return 'Password must contain at least one uppercase letter';
    }
    if (!RegExp('[a-z]').hasMatch(v)) {
      return 'Password must contain at least one lowercase letter';
    }
    if (!RegExp(r'\d').hasMatch(v)) {
      return 'Password must contain at least one digit';
    }
    if (!RegExp(r'[^A-Za-z0-9\s]').hasMatch(v)) {
      return 'Password must contain at least one special character';
    }
    return null;
  }

  static String? signupPassword(String? value) =>
      _passwordPolicy(value, 'Password is required');

  /// `refine(password === confirmPassword)`.
  static String? signupConfirmPassword(String? value, String password) =>
      (value ?? '') == password ? null : 'Passwords do not match';

  // ── Forgot password (`forgotPasswordSchema`) ───────────────────────────

  static String? forgotEmail(String? value) =>
      _isEmail(value) ? null : 'Please enter a valid email address';

  // ── Reset password / verify email ──────────────────────────────────────

  /// `z.string().length(6)` — used for both the reset and the verification
  /// code. Length only, exactly as the web.
  static String? otpCode(String? value) =>
      (value ?? '').length == 6 ? null : 'Code must be 6 digits';

  /// The same policy as sign-up: the API enforces one policy on every route
  /// that sets a password, reset included.
  static String? resetNewPassword(String? value) =>
      _passwordPolicy(value, 'New password is required');

  static String? resetConfirmPassword(String? value, String newPassword) =>
      (value ?? '') == newPassword ? null : 'Passwords do not match';
}
