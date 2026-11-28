/// Form field validators for the booking form.
class Validators {
  Validators._();

  static final RegExp _emailRegex = RegExp(
    r'^[\w.+-]+@[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)*\.[A-Za-z]{2,}$',
  );

  static String? fullName(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Please enter your full name';
    if (v.length < 3) return 'Name must be at least 3 characters';
    return null;
  }

  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Please enter your email';
    if (!_emailRegex.hasMatch(v)) return 'Please enter a valid email';
    return null;
  }

  static String? guests(String? value) => _intInRange(
    value,
    min: 1,
    max: 6,
    emptyMessage: 'Please enter number of guests',
    rangeMessage: 'Guests must be between 1 and 6',
  );

  static String? nights(String? value) => _intInRange(
    value,
    min: 1,
    max: 30,
    emptyMessage: 'Please enter number of nights',
    rangeMessage: 'Nights must be between 1 and 30',
  );

  static String? _intInRange(
    String? value, {
    required int min,
    required int max,
    required String emptyMessage,
    required String rangeMessage,
  }) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return emptyMessage;
    final n = int.tryParse(v);
    if (n == null) return 'Please enter a whole number';
    if (n < min || n > max) return rangeMessage;
    return null;
  }
}
