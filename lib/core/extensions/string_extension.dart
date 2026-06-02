extension StringX on String {
  /// Capitalises the first character only.
  String get capitalised =>
      isEmpty ? this : '${this[0].toUpperCase()}${substring(1)}';

  /// Title-cases each word in the string.
  String get titleCase => split(' ')
      .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
      .join(' ');

  /// Returns true if the string is a valid email address.
  bool get isValidEmail => RegExp(
          r'^[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}$')
      .hasMatch(trim());

  /// Trims and returns null if blank, useful for optional form fields.
  String? get nullIfEmpty => trim().isEmpty ? null : trim();

  /// Truncates to [maxLength] and appends '…' if longer.
  String truncate(int maxLength) =>
      length <= maxLength ? this : '${substring(0, maxLength)}…';

  /// Returns the file extension from a path, e.g. "document.pdf" → "pdf".
  String get fileExtension {
    final dot = lastIndexOf('.');
    return dot == -1 ? '' : substring(dot + 1).toLowerCase();
  }

  /// Returns just the file name from a full path.
  String get fileName {
    final slash = lastIndexOf('/');
    return slash == -1 ? this : substring(slash + 1);
  }

  /// Formats a UUID to display only first 8 chars.
  String get shortId => length > 8 ? substring(0, 8) : this;

  /// Removes all whitespace.
  String get noWhitespace => replaceAll(RegExp(r'\s+'), '');

  /// Returns initials (up to 2 chars) for an avatar placeholder.
  String get initials {
    final parts = trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[parts.length - 1][0]}'.toUpperCase();
  }
}

extension NullableStringX on String? {
  bool get isNullOrEmpty => this == null || this!.trim().isEmpty;
  String get orEmpty => this ?? '';
}
