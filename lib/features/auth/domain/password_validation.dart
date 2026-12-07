import 'package:flutter/foundation.dart';

/// Password requirement definition used for validation and hint UI.
@immutable
class PasswordRequirement {
  const PasswordRequirement({
    required this.key,
    required this.isMet,
  });

  /// Localization key of the hint shown to the user.
  final String key;

  /// Whether the currently typed password satisfies this requirement.
  final bool isMet;
}

/// Validates sign-up password strength and produces per-requirement hints.
class PasswordValidation {
  static const int minLength = 8;

  static bool hasMinLength(String password) => password.length >= minLength;
  static bool hasUppercase(String password) => password.contains(RegExp(r'[A-Z]'));
  static bool hasLowercase(String password) => password.contains(RegExp(r'[a-z]'));
  static bool hasDigit(String password) => password.contains(RegExp(r'[0-9]'));
  static bool hasSpecialChar(String password) =>
      password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>\-_+=\[\]\\/~`;]'));

  /// All requirements for a strong password, evaluated against [password].
  static List<PasswordRequirement> evaluate(String password) => [
        PasswordRequirement(
          key: 'auth.password_requirement_min_length',
          isMet: hasMinLength(password),
        ),
        PasswordRequirement(
          key: 'auth.password_requirement_uppercase',
          isMet: hasUppercase(password),
        ),
        PasswordRequirement(
          key: 'auth.password_requirement_lowercase',
          isMet: hasLowercase(password),
        ),
        PasswordRequirement(
          key: 'auth.password_requirement_digit',
          isMet: hasDigit(password),
        ),
        PasswordRequirement(
          key: 'auth.password_requirement_special',
          isMet: hasSpecialChar(password),
        ),
      ];

  /// Returns the localization keys of every unmet requirement.
  static List<String> unmetRequirements(String password) =>
      evaluate(password).where((r) => !r.isMet).map((r) => r.key).toList();

  /// True when every requirement is met.
  static bool isStrong(String password) =>
      unmetRequirements(password).isEmpty;
}
