import '../../data/campus.dart';

/// Checks for the sign-up form. Each returns an error message to show
/// under the field, or null when the value is fine.
abstract final class SignupRules {
  static const nameMax = 60;
  static const rollMin = 5;
  static const rollMax = 15;

  static String? name(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Enter your full name.';
    if (v.length < 2) return 'Name is too short.';
    if (v.length > nameMax) return 'Use at most $nameMax characters.';
    return null;
  }

  static final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  /// Any valid email is accepted (owner, 2026-12-08).
  static String? email(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Enter your email.';
    if (!_email.hasMatch(v)) return 'Enter an email like name@college.ac.in.';
    return null;
  }

  static final _roll = RegExp(r'^[A-Za-z0-9]+$');

  /// Letters and digits only. The exact college pattern isn't enforced, so
  /// real roll numbers are never rejected by a guess.
  static String? rollNumber(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Enter your roll number.';
    if (!_roll.hasMatch(v)) return 'Use letters and numbers only, no spaces.';
    if (v.length < rollMin || v.length > rollMax) {
      return 'Roll numbers are $rollMin to $rollMax characters.';
    }
    return null;
  }

  /// Length is the rule that matters; no forced symbols or capitals
  /// (current NIST guidance). Long passphrases are welcome.
  static const passwordMin = 8;
  static const passwordMax = 64;

  static String? password(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Enter a password.';
    if (v.length < passwordMin) {
      return 'Use at least $passwordMin characters.';
    }
    if (v.length > passwordMax) return 'Use at most $passwordMax characters.';
    return null;
  }

  static String? hostel(String? value) {
    if (value == null) return 'Choose your hostel block.';
    if (!Hostels.all.contains(value)) {
      return 'Choose a hostel block from the list.';
    }
    return null;
  }

  static String? confirmPassword(String? value, String password) {
    if ((value ?? '').isEmpty) return 'Enter the password again.';
    if (value != password) return 'Passwords don\'t match.';
    return null;
  }
}
