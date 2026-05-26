/// Extension methods on [String].
extension StringExtension on String {
  /// Returns the string with all leading and trailing whitespace removed.
  String get removeWhiteSpace => trim();

  /// Returns true if the string is null or empty after trimming.
  bool get isBlank => trim().isEmpty;

  /// Returns true if the string is not null and not empty.
  bool get isNotBlank => !isBlank;

  /// Capitalizes the first letter of the string.
  String get capitalize {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }

  /// Capitalizes the first letter of each word.
  String get titleCase =>
      split(' ').map((w) => w.isEmpty ? w : w.capitalize).join(' ');

  /// Parses to int safely. Returns null on parse failure.
  int? toIntOrNull() => int.tryParse(this);

  /// Parses to double safely. Returns null on parse failure.
  double? toDoubleOrNull() => double.tryParse(this);

  /// Returns initials for a display name (up to 2 characters).
  String get initials {
    final parts = trim().split(' ').where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  /// Returns true if the string is a valid email address.
  bool get isValidEmail {
    final regex = RegExp(r'^[\w\-.]+@([\w\-]+\.)+[\w\-]{2,}$');
    return regex.hasMatch(trim());
  }

  /// Returns true if the string is a valid phone number (basic check).
  bool get isValidPhone {
    final cleaned = replaceAll(RegExp(r'[\s\-().+]'), '');
    return cleaned.length >= 7 && cleaned.length <= 15;
  }
}

/// Extension methods on nullable [String].
extension NullableStringExtension on String? {
  /// Returns the value or an empty string if null.
  String get orEmpty => this ?? '';

  /// Returns true if null or empty.
  bool get isNullOrBlank => this == null || this!.trim().isEmpty;
}
