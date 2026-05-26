/// Form and field validation helpers.
class FormValidations {
  FormValidations._();

  // ─── Required ─────────────────────────────────────────────────────────────────
  static String? required(String? value, {String? label}) {
    if (value == null || value.trim().isEmpty) {
      return label != null ? '$label is required.' : 'This field is required.';
    }
    return null;
  }

  // ─── Email ────────────────────────────────────────────────────────────────────
  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return null; // Let required() handle empty
    final regex = RegExp(r'^[\w\-.]+@([\w\-]+\.)+[\w\-]{2,}$');
    if (!regex.hasMatch(value.trim())) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  // ─── Phone ────────────────────────────────────────────────────────────────────
  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final cleaned = value.replaceAll(RegExp(r'[\s\-().+]'), '');
    if (cleaned.length < 7 || cleaned.length > 15) {
      return 'Enter a valid phone number.';
    }
    return null;
  }

  // ─── URL ─────────────────────────────────────────────────────────────────────
  static String? url(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final uri = Uri.tryParse(value.trim());
    if (uri == null || !uri.hasScheme) {
      return 'Enter a valid URL (include http/https).';
    }
    return null;
  }

  // ─── Min / Max Length ─────────────────────────────────────────────────────────
  static String? minLength(String? value, int min, {String? label}) {
    if (value == null || value.length < min) {
      return '${label ?? 'Field'} must be at least $min characters.';
    }
    return null;
  }

  static String? maxLength(String? value, int max, {String? label}) {
    if (value != null && value.length > max) {
      return '${label ?? 'Field'} must be at most $max characters.';
    }
    return null;
  }

  // ─── Compose multiple validators ─────────────────────────────────────────────
  static String? compose(String? value, List<String? Function(String?)> validators) {
    for (final v in validators) {
      final error = v(value);
      if (error != null) return error;
    }
    return null;
  }
}
